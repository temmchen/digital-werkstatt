classdef TestReference < matlab.unittest.TestCase
    %TESTREFERENCE Reference cases R1-R6 from shared/reference (shared with the JavaScript tests).

    properties (TestParameter)
        caseFile = TestReference.listCases();
    end

    methods (Static)
        function files = listCases()
            folder = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'shared', 'reference');
            listing = dir(fullfile(folder, '*.json'));
            files = sort({listing.name});
        end
    end

    methods (TestClassSetup)
        function addRoot(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (Test)
        function referenceCase(testCase, caseFile)
            ref = jsondecode(fileread(fullfile(dw.root(), 'shared', 'reference', caseFile)));
            result = dw.sim.simulate(ref.circuit, ref.stimulus);
            testCase.verifyEqual(char('0' + result.unstable), ref.expect.unstable, 'unstable flags');
            if isfield(ref.expect, 'signals')
                % jsondecode renames keys such as "B1.NQ"; read the names from the raw text instead
                names = TestReference.rawKeys(fullfile(dw.root(), 'shared', 'reference', caseFile), 'signals');
                values = struct2cell(ref.expect.signals);
                for i = 1:numel(names)
                    testCase.verifyEqual(dw.sim.signalString(result, names{i}), values{i}, ...
                        sprintf('%s signal %s', ref.id, names{i}));
                end
            end
            if isfield(ref.expect, 'counters')
                ids = fieldnames(ref.expect.counters);
                blockIds = {result.net.blocks.id};
                for i = 1:numel(ids)
                    b = find(strcmp(blockIds, ids{i}), 1);
                    testCase.verifyEqual(result.counters(:, b).', ref.expect.counters.(ids{i})(:).', ...
                        sprintf('%s counter %s', ref.id, ids{i}));
                end
            end
        end

        function orderIndependent(testCase, caseFile)
            ref = jsondecode(fileread(fullfile(dw.root(), 'shared', 'reference', caseFile)));
            circuit = dw.io.normalizeCircuit(ref.circuit);
            a = dw.sim.simulate(circuit, ref.stimulus);
            circuit.blocks = fliplr(circuit.blocks);
            b = dw.sim.simulate(circuit, ref.stimulus);
            for i = 1:numel(circuit.outputs)
                id = circuit.outputs{i}.id;
                testCase.verifyEqual(dw.sim.signalString(b, id), dw.sim.signalString(a, id));
            end
            testCase.verifyEqual(b.unstable, a.unstable);
        end
    end

    methods (Static)
        function names = rawKeys(file, section)
            text = fileread(file);
            body = regexp(text, ['"' section '"\s*:\s*\{([^}]*)\}'], 'tokens', 'once');
            names = regexp(body{1}, '"([^"]+)"\s*:', 'tokens');
            names = cellfun(@(c) c{1}, names, 'UniformOutput', false);
        end
    end
end
