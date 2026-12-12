classdef TestExport < matlab.unittest.TestCase
    %TESTEXPORT PDF export runs for the sample exercises in every language.

    methods (TestClassSetup)
        function addRoot(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (Test)
        function worksheetAndProtocol(testCase)
            folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            exercise = fullfile(dw.root(), 'shared', 'exercises', '3.2_rs_priority.json');
            codes = dw.i18n.Translator.available();
            for i = 1:numel(codes)
                a = dw.export.worksheet(exercise, fullfile(folder, ['w_' codes{i} '.pdf']), 'Language', codes{i});
                b = dw.export.worksheet(exercise, fullfile(folder, ['s_' codes{i} '.pdf']), 'Language', codes{i}, 'Solution', true);
                c = dw.export.protocol(dw.io.loadCircuit(exercise), fullfile(folder, ['p_' codes{i} '.pdf']), 'Language', codes{i});
                for file = {a, b, c}
                    info = dir(file{1});
                    testCase.verifyGreaterThan(info.bytes, 5000);
                    head = fileread(file{1});
                    testCase.verifyEqual(head(1:5), '%PDF-');
                end
            end
            testCase.verifyEmpty(findall(groot, 'Type', 'figure'), 'export leaves no figures behind');
        end

        function longDiagramWraps(testCase)
            folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            circuit = dw.io.loadCircuit(fullfile(dw.root(), 'shared', 'exercises', '4.1_counter_up.json'));
            result = dw.sim.simulate(circuit, struct(), 200);
            file = dw.export.protocol(circuit, fullfile(folder, 'long.pdf'), 'Result', result);
            testCase.verifyTrue(isfile(file));
        end

        function noToolboxNeeded(testCase)
            files = dir(fullfile(dw.root(), '+dw', '**', '*.m'));
            paths = arrayfun(@(f) fullfile(f.folder, f.name), files, 'UniformOutput', false);
            [~, products] = matlab.codetools.requiredFilesAndProducts(paths);
            testCase.verifyEqual({products.Name}, {'MATLAB'});
        end
    end
end
