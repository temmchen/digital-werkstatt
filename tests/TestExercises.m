classdef TestExercises < matlab.unittest.TestCase
    %TESTEXERCISES Every exercise loads, is complete in DE and FR, and its model solution passes its own check.

    properties (TestParameter)
        exerciseFile = TestExercises.files();
    end

    methods (Static)
        function names = files()
            folder = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'shared', 'exercises');
            listing = dir(fullfile(folder, '*.json'));
            names = sort({listing.name});
        end
    end

    methods (TestClassSetup)
        function addRoot(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (Test)
        function lockedParameter(testCase)
            % 4.5: a counter set to modulo 10 must not count as the built reset
            ex = dw.exercise.load('4.5');
            testCase.verifyTrue(dw.exercise.checkCircuit(ex, ex.circuit).passed);
            cheat = ex.circuit;
            keep = cellfun(@(b) ~strcmp(b.type, 'and'), cheat.blocks);
            cheat.blocks = cheat.blocks(keep);
            for i = 1:numel(cheat.blocks)
                if strcmp(cheat.blocks{i}.type, 'counter_up')
                    cheat.blocks{i}.modulo = 10;
                end
            end
            ids = cellfun(@(b) b.id, cheat.blocks, 'UniformOutput', false);
            cheat.wires = cheat.wires(cellfun(@(w) ~startsWith(w.to, 'B') || any(startsWith(w.to, ids)), cheat.wires));
            res = dw.exercise.checkCircuit(ex, cheat);
            testCase.verifyFalse(res.passed);
            testCase.verifyEqual(res.locked, {'B1.modulo'});
        end

        function emptyStimulus(testCase)
            % as in JavaScript: an empty struct means the circuit's own patterns
            ref = jsondecode(fileread(fullfile(dw.root(), 'shared', 'reference', 'R3_latch.json')));
            c = dw.io.normalizeCircuit(ref.circuit);
            testCase.verifyEqual(dw.sim.simulate(c, struct()).matrix, dw.sim.simulate(c).matrix);
        end

        function exercise(testCase, exerciseFile)
            ex = dw.exercise.load(fullfile(dw.root(), 'shared', 'exercises', exerciseFile));
            testCase.verifyTrue(any(strcmp(ex.type, {'Z', 'W', 'B', 'F', 'D', 'G'})));
            testCase.verifyTrue(startsWith(exerciseFile, [ex.id '_']), 'file name starts with the id');
            for field = {'title', 'text', 'practice'}
                for lang = {'de', 'fr'}
                    testCase.verifyNotEmpty(strtrim(ex.(field{1}).(lang{1})), [field{1} ' ' lang{1}]);
                end
            end
            testCase.verifyGreaterThanOrEqual(numel(ex.hints.de), 2);
            testCase.verifyEqual(numel(ex.hints.fr), numel(ex.hints.de));

            net = dw.sim.compile(ex.circuit);
            % an unused counter reset may stay open (counts as 0); everything else must be wired
            counters = {net.blocks(strcmp({net.blocks.category}, 'counter')).id};
            open = setdiff(net.open, strcat(counters, '.R'));
            testCase.verifyEmpty(open, 'model circuit has no open pins');
            geo = dw.draw.layout(ex.circuit);
            testCase.verifyFalse(any(geo.failed), 'all wires of the model circuit can be routed');
            result = dw.sim.simulate(ex.circuit, ex.stimulus);
            testCase.verifyFalse(any(result.unstable), 'model circuit is stable for the exercise stimulus');

            task = ex.task;
            hasTask = ~isempty(task.draw) || task.table || task.build || ~isempty(task.faulty) || task.free || ~isempty(task.find);
            if ~isempty(task.find)
                % the shortest equation fits the diagram (same text as in JavaScript); a constant does not
                text = dw.exercise.findSolutionText(ex, result);
                testCase.verifyTrue(dw.exercise.checkEquation(ex, text).passed, 'solution of the diagram passes');
                testCase.verifyFalse(dw.exercise.checkEquation(ex, 'Q = 0').passed);
                testCase.verifyEqual(dw.exercise.checkEquation(ex, 'Q = ').error.key, 'logic.errEnd');
            end
            testCase.verifyTrue(hasTask || strcmp(ex.type, 'D'), 'exercise has a task');
            if ~isempty(task.draw) || ~isempty(task.counters)
                answer = struct();
                for i = 1:numel(task.draw)
                    answer.(task.draw{i}) = dw.sim.signalString(result, task.draw{i});
                end
                ids = {result.net.blocks.id};
                for i = 1:numel(task.counters)
                    answer.(task.counters{i}) = result.counters(:, strcmp(ids, task.counters{i})).';
                end
                res = dw.exercise.checkTraces(ex, answer);
                testCase.verifyTrue(res.passed, 'solution passes the trace check');
                res = dw.exercise.checkTraces(ex, struct());
                testCase.verifyFalse(res.passed, 'empty answer fails');
            end
            if task.table
                tt = dw.exercise.truthTable(ex.circuit);
                testCase.verifyTrue(tt.valid, 'truth table task needs a combinational circuit');
                testCase.verifyTrue(dw.exercise.checkTable(ex, tt.out).passed);
                testCase.verifyFalse(dw.exercise.checkTable(ex, 1 - tt.out).passed);
            end
            if task.build || ~isempty(task.faulty)
                res = dw.exercise.checkCircuit(ex, ex.circuit);
                testCase.verifyTrue(res.passed, 'model circuit passes the circuit check');
                if ~res.combinational
                    testCase.verifyNotEmpty(fieldnames(task.test), 'sequential build task needs task.test');
                    expected = dw.sim.simulate(ex.circuit, task.test);
                    testCase.verifyFalse(any(expected.unstable), 'model is stable for the hidden test');
                end
                empty = ex.circuit;
                empty.blocks = {};
                empty.wires = {};
                testCase.verifyFalse(dw.exercise.checkCircuit(ex, empty).passed, 'empty circuit fails');
            end
            if ~isempty(task.faulty)
                testCase.verifyFalse(dw.exercise.checkCircuit(ex, task.faulty).passed, 'faulty circuit fails the check');
                testCase.verifyFalse(any(dw.draw.layout(task.faulty).failed));
            end
        end
    end
end
