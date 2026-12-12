classdef TestBlocks < matlab.unittest.TestCase
    %TESTBLOCKS Every block type with its parameter combinations.

    methods (TestClassSetup)
        function addRoot(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (Static)
        function c = gateCircuit(type, n, negated)
            c = struct('format', 'digital-werkstatt/1');
            c.inputs = arrayfun(@(i) struct('id', sprintf('I%d', i), 'name', char('A' + i - 1), 'type', 'switch'), ...
                1:n, 'UniformOutput', false);
            c.outputs = {struct('id', 'Q1', 'name', 'Q')};
            blk = struct('id', 'B1', 'type', type);
            if ~strcmp(type, 'not')
                blk.inputs = n;
                blk.negated = negated;
            end
            c.blocks = {blk};
            c.wires = [arrayfun(@(i) struct('from', sprintf('I%d', i), 'to', sprintf('B1.%d', i)), ...
                1:n, 'UniformOutput', false), {struct('from', 'B1', 'to', 'Q1')}];
        end

        function [c, stim] = allCombinations(c)
            n = numel(c.inputs);
            stim = struct();
            for i = 1:n
                bits = bitget(0:2 ^ n - 1, n - i + 1);
                stim.(sprintf('I%d', i)) = char('0' + bits);
            end
        end
    end

    methods (Test)
        function gates(testCase)
            for n = 2:4
                masks = [{[]}, num2cell(1:n), {1:n}];
                for m = 1:numel(masks)
                    for type = {'and', 'or'}
                        [c, stim] = TestBlocks.allCombinations(TestBlocks.gateCircuit(type{1}, n, masks{m}));
                        r = dw.sim.simulate(c, stim);
                        in = zeros(2 ^ n, n);
                        for i = 1:n
                            in(:, i) = stim.(sprintf('I%d', i)) == '1';
                        end
                        in(:, masks{m}) = ~in(:, masks{m});
                        if strcmp(type{1}, 'and')
                            expected = all(in, 2).';
                        else
                            expected = any(in, 2).';
                        end
                        testCase.verifyEqual(dw.sim.signalString(r, 'Q1'), char('0' + expected), ...
                            sprintf('%s, %d inputs, negated [%s]', type{1}, n, num2str(masks{m})));
                        testCase.verifyFalse(any(r.unstable));
                    end
                end
            end
        end

        function inverter(testCase)
            c = TestBlocks.gateCircuit('not', 1, []);
            r = dw.sim.simulate(c, struct('I1', '0110'));
            testCase.verifyEqual(dw.sim.signalString(r, 'Q1'), '1001');
        end

        function openInputCountsAsZero(testCase)
            c = TestBlocks.gateCircuit('or', 2, []);
            c.wires(2) = [];
            net = dw.sim.compile(c);
            testCase.verifyEqual(net.open, {'B1.2'});
            r = dw.sim.simulate(c, struct('I1', '0101', 'I2', '1111'));
            testCase.verifyEqual(dw.sim.signalString(r, 'Q1'), '0101');
        end

        function rsPriorities(testCase)
            s = '0100011000110';
            r = '0001001010110';
            expected = struct('reset', '0110010000000', 'set', '0110011100111', 'none', '0110010000000');
            forbidden = struct('reset', '0000000000000', 'set', '0000000000000', 'none', '0000001000110');
            for priority = {'reset', 'set', 'none'}
                c = struct('format', 'digital-werkstatt/1');
                c.inputs = {struct('id', 'I1', 'name', 'S', 'type', 'switch'), struct('id', 'I2', 'name', 'R', 'type', 'switch')};
                c.outputs = {struct('id', 'Q1', 'name', 'Q'), struct('id', 'Q2', 'name', 'NQ')};
                c.blocks = {struct('id', 'B1', 'type', 'rs', 'priority', priority{1})};
                c.wires = {struct('from', 'I1', 'to', 'B1.S'), struct('from', 'I2', 'to', 'B1.R'), ...
                    struct('from', 'B1.Q', 'to', 'Q1'), struct('from', 'B1.NQ', 'to', 'Q2')};
                res = dw.sim.simulate(c, struct('I1', s, 'I2', r));
                q = dw.sim.signalString(res, 'Q1');
                nq = dw.sim.signalString(res, 'Q2');
                testCase.verifyEqual(q, expected.(priority{1}), priority{1});
                testCase.verifyEqual(char('0' + res.forbidden(:, 1).'), forbidden.(priority{1}), priority{1});
                ok = res.forbidden(:, 1).' | (q ~= nq);
                testCase.verifyTrue(all(ok), 'NQ is the complement of Q except in the forbidden state');
                testCase.verifyTrue(all(q(res.forbidden(:, 1)) == '0' & nq(res.forbidden(:, 1)) == '0'));
            end
        end

        function counters(testCase)
            clock = repmat('01', 1, 40);
            for bits = 1:8
                for edge = {'rising', 'falling'}
                    for type = {'counter_up', 'counter_down'}
                        for modulo = unique([2 ^ bits, max(2, 2 ^ bits - 1), min(2 ^ bits, 6)])
                            start = min(1, modulo - 1);
                            c = struct('format', 'digital-werkstatt/1');
                            c.inputs = {struct('id', 'I1', 'name', 'C', 'type', 'switch'), ...
                                struct('id', 'I2', 'name', 'R', 'type', 'switch')};
                            c.outputs = {};
                            c.blocks = {struct('id', 'B1', 'type', type{1}, 'bits', bits, 'edge', edge{1}, ...
                                'start', start, 'modulo', modulo, 'threshold', 3)};
                            c.wires = {struct('from', 'I1', 'to', 'B1.C'), struct('from', 'I2', 'to', 'B1.R')};
                            reset = repmat('0', 1, 80);
                            reset(31:33) = '1';
                            res = dw.sim.simulate(c, struct('I1', clock, 'I2', reset));
                            dir = 1 - 2 * strcmp(type{1}, 'counter_down');
                            value = start;
                            expected = zeros(1, 80);
                            for k = 0:79
                                if reset(k + 1) == '1'
                                    value = start;
                                elseif k > 0
                                    up = clock(k) == '0' && clock(k + 1) == '1';
                                    down = clock(k) == '1' && clock(k + 1) == '0';
                                    if (strcmp(edge{1}, 'rising') && up) || (strcmp(edge{1}, 'falling') && down)
                                        value = mod(value + dir, modulo);
                                    end
                                end
                                expected(k + 1) = value;
                            end
                            label = sprintf('%s %d bit %s mod %d', type{1}, bits, edge{1}, modulo);
                            testCase.verifyEqual(res.counters(:, 1).', expected, label);
                            weights = 2 .^ (0:bits - 1);
                            testCase.verifyEqual((res.matrix(:, 3:2 + bits) * weights.').', expected, label);
                            testCase.verifyEqual(res.matrix(:, 3 + bits).', expected >= 3, label);
                        end
                    end
                end
            end
        end

        function clockAndButtons(testCase)
            in = struct('id', 'I1', 'name', 'C', 'type', 'clock', 'period', 5, 'high', 2);
            levels = arrayfun(@(k) dw.sim.inputLevel(in, '', k), 0:9);
            testCase.verifyEqual(char('0' + levels), '0001100011');
            testCase.verifyTrue(dw.sim.inputLevel(struct('type', 'pushbutton_nc'), '0', 3));
            testCase.verifyFalse(dw.sim.inputLevel(struct('type', 'pushbutton_no'), '1', 3));
            testCase.verifyTrue(dw.sim.inputLevel(struct('type', 'switch'), '01', 3));
        end

        function stepMatchesSimulate(testCase)
            ref = jsondecode(fileread(fullfile(dw.root(), 'shared', 'reference', 'R5_modulo10.json')));
            batch = dw.sim.simulate(ref.circuit, ref.stimulus);
            net = dw.sim.compile(ref.circuit);
            state = dw.sim.reset(net);
            for k = 0:batch.steps - 1
                [state, rec] = dw.sim.step(net, state, ref.stimulus.I1(k + 1) == '1');
                testCase.verifyEqual(rec.sig, batch.matrix(k + 1, :));
            end
        end
    end
end
