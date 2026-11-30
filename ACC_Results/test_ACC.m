clc;

mdl = 'ACC_Model';
load_system(mdl);

% Test scenarios
tests = {
    'TC01_Speed_Control',       80, 100, 0;
    'TC02_Distance_Control',    80,  60, 0;
    'TC03_Emergency_Braking',   10,  80, 0;
    'TC04_Sensor_Fault',        80,  60, 1;
};

results = cell(4,2);

for k = 1:size(tests,1)

    fprintf('\nRunning %s...\n', tests{k,1});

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
        [mdl '/Step'],'After', ...
        num2str(tests{k,4}));

    try
        out = sim(in);

        results{k,1} = tests{k,1};
        results{k,2} = 'COMPLETED';

        fprintf('Simulation completed.\n');

    catch ME

        results{k,1} = tests{k,1};
        results{k,2} = 'ERROR';

        fprintf('%s\n',ME.message);

    end
end

T = cell2table(results, ...
    'VariableNames',{'Test_Case','Status'});

disp(T);

writetable(T,'ACC_Test_Results.csv');

disp('Test execution finished.');