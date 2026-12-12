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
            testCase.verifyEqual(TestExport.pageSizes(file), [595 842], 'one A4 page even for 200 steps');
        end

        function everySheetOnePage(testCase)
            % every worksheet, solution and protocol is exactly one A4 page (portrait)
            folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            files = dir(fullfile(dw.root(), 'shared', 'exercises', '*.json'));
            for i = 1:numel(files)
                ex = dw.exercise.load(fullfile(files(i).folder, files(i).name));
                for solution = [false true]
                    f = dw.export.worksheet(ex, fullfile(folder, sprintf('%s_%d.pdf', ex.id, solution)), ...
                        'Solution', solution, 'Language', 'fr');
                    testCase.verifyEqual(TestExport.pageSizes(f), [595 842], sprintf('%s solution=%d', ex.id, solution));
                end
            end
            examples = dir(fullfile(dw.root(), 'shared', 'examples', '*.json'));
            for i = 1:numel(examples)
                c = dw.io.loadCircuit(fullfile(examples(i).folder, examples(i).name));
                f = dw.export.protocol(c, fullfile(folder, ['p_' examples(i).name '.pdf']));
                testCase.verifyEqual(TestExport.pageSizes(f), [595 842], examples(i).name);
            end
            testCase.verifyEmpty(findall(groot, 'Type', 'figure'), 'no figures left behind');
        end
    end

    methods (Static)
        function sz = pageSizes(file)
            %PAGESIZES One row [width height] in points (rounded) per page of a PDF.
            fid = fopen(file, 'r');
            raw = char(fread(fid, Inf, 'uint8=>uint8')');
            fclose(fid);
            boxes = regexp(raw, '/MediaBox\s*\[\s*([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)\s*\]', 'tokens');
            nPages = numel(regexp(raw, '/Type\s*/Page(?![s\w])', 'match'));
            sz = zeros(0, 2);
            for i = 1:min(numel(boxes), max(nPages, 1))
                b = str2double(boxes{i});
                sz(end + 1, :) = round([b(3) - b(1), b(4) - b(2)]); %#ok<AGROW>
            end
            if nPages ~= size(sz, 1)
                sz = zeros(nPages, 2);      % compressed or unexpected structure: report the page count
            end
        end

        function noToolboxNeeded(testCase)
            files = dir(fullfile(dw.root(), '+dw', '**', '*.m'));
            paths = arrayfun(@(f) fullfile(f.folder, f.name), files, 'UniformOutput', false);
            [~, products] = matlab.codetools.requiredFilesAndProducts(paths);
            testCase.verifyEqual({products.Name}, {'MATLAB'});
        end
    end
end
