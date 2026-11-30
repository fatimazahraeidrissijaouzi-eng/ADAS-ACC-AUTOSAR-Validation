clc;

mdl = 'ACC_Model';
load_system(mdl);

tests = {
    'TC01_Speed_Control',       80, 100, 0;
    'TC02_Distance_Control',    80,  60, 0;
    'TC03_Emergency_Braking',   10,  80, 0;
    'TC04_Sensor_Fault',        80,  60, 1;
};

results = cell(4,3);

for k = 1:size(tests,1)

    fprintf('\nRunning %s...\n',tests{k,1});

    in = Simulink.SimulationInput(mdl);

    in = in.setModelParameter('StopTime','30');

    in = in.setBlockParameter( ...
        [mdl '/Initial_Distance_m'], ...
        'Value',num2str(tests{k,2}));

    in = in.setBlockParameter( ...
        [mdl '/Target_Speed_ms'], ...
        'Value',num2str(tests{k,3}/3.6));

    in = in.setBlockParameter( ...
        [mdl '/Step'],'Time','5');

    in = in.setBlockParameter( ...
        [mdl '/Step'],'Before','0');

    in = in.setBlockParameter( ...
        [mdl '/Step'],'After',num2str(tests{k,4}));

    try

        out = sim(in);
        L = out.logsout;

        d = L.getElement('distance').Values;
        v = L.getElement('ego_speed').Values;
        a = L.getElement('accel_cmd').Values;
        s = L.getElement('acc_state').Values;
        m = L.getElement('stateflow_mode').Values;
        f = L.getElement('sensor_fault').Values;

        % Common safety checks
        assert(all(d.Data(:) > 0), ...
            'Collision detected');

        assert(all(v.Data(:) >= -1e-6), ...
            'Negative vehicle speed');

        assert(all(a.Data(:) >= -3.0001 & ...
                   a.Data(:) <= 2.0001), ...
            'Acceleration limits violated');

        % Controller / Stateflow consistency
        t = s.Time(:);
        [tm,idx] = unique(m.Time(:),'last');
        md = double(m.Data(:));

        mode = interp1(tm,md(idx),t, ...
            'previous','extrap');

        valid = t > 0;

        assert(all(double(s.Data(valid)) == ...
            mode(valid)), ...
            'Controller and Stateflow mismatch');

        % Scenario-specific checks
        switch k

            case 1

                assert(abs(v.Data(end)-100/3.6)<0.5, ...
                    'Desired speed not reached');

                assert(s.Data(end)==0, ...
                    'Speed control mode not reached');

            case 2

                assert(abs(v.Data(end)-60/3.6)<0.5, ...
                    'Target speed not reached');

                assert(abs(d.Data(end)-40)<2, ...
                    'Following distance incorrect');

                assert(s.Data(end)==1, ...
                    'Distance control mode not reached');

            case 3

                assert(any(s.Data(:)==2), ...
                    'Emergency mode not activated');

                assert(any(a.Data(:)<=-2.99), ...
                    'Emergency braking not activated');

                assert(abs(v.Data(end)-80/3.6)<0.5, ...
                    'Target speed not recovered');

            case 4

                assert(all(f.Data(f.Time<5)==0), ...
                    'Unexpected early sensor fault');

                assert(any(f.Data(f.Time>=5)==1), ...
                    'Sensor fault not detected');

                assert(s.Data(end)==3, ...
                    'Controller fault mode not reached');

                assert(m.Data(end)==3, ...
                    'Stateflow fault mode not reached');

                assert(v.Data(end)<0.1, ...
                    'Vehicle did not stop');

        end

        results(k,:) = {tests{k,1},'PASS','OK'};

        fprintf('PASS\n');

    catch ME

        results(k,:) = {tests{k,1},'FAIL',ME.message};

        fprintf('FAIL: %s\n',ME.message);

    end

end

T = cell2table(results,'VariableNames', ...
    {'Test_Case','Status','Details'});

disp(T);

writetable(T,'ACC_Validation_Results.csv');

passed = sum(strcmp(results(:,2),'PASS'));

fprintf('\nPassed: %d / %d\n',passed,size(tests,1));

fprintf('Success rate: %.1f %%\n', ...
    100*passed/size(tests,1));