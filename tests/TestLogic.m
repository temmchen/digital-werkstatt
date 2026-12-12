classdef TestLogic < matlab.unittest.TestCase
    %TESTLOGIC Switching functions: MATLAB must give exactly the results of the web
    %   version stored in shared/logic/reference.json (node web/tools/logicref.mjs).

    properties (Constant)
        Ref = jsondecode(fileread(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'shared', 'logic', 'reference.json')))
    end

    methods (TestClassSetup)
        function addPath(testCase)
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fileparts(fileparts(mfilename('fullpath')))));
        end
    end

    methods (Test)
        function equations(tc)
            cases = TestLogic.asCells(tc.Ref.equations);
            for i = 1:numel(cases)
                c = cases{i};
                label = sprintf('case %d: %s', i, c.text);
                if isfield(c, 'error')
                    try
                        dw.logic.fromEquations(c.text);
                        tc.verifyFail([label ': no error']);
                    catch err
                        tc.assertEqual(err.identifier, 'dw:logic:error', [label ': ' err.message]);
                        info = dw.logic.errorInfo(err);
                        tc.verifyEqual(info.key, c.error, label);
                        tc.verifyEqual(info.pos, c.pos, label);
                        tc.verifyEqual(reshape(info.args, 1, []), TestLogic.cellRow(c.args), label);
                    end
                    continue
                end
                r = dw.logic.fromEquations(c.text);
                tc.verifyEqual(r.inputs, TestLogic.cellRow(c.inputs), label);
                eqs = TestLogic.asCells(c.equations);
                tc.verifyEqual({r.equations.name}, cellfun(@(e) e.name, eqs, 'UniformOutput', false), label);
                tc.verifyEqual(arrayfun(@(e) dw.logic.format(e.ast), r.equations, 'UniformOutput', false), ...
                    cellfun(@(e) e.formatted, eqs, 'UniformOutput', false), label);
                tc.verifyEqual(r.table.out, reshape(double(c.out), size(r.table.out)), label);
                TestLogic.sameCircuit(tc, r.circuit, c.circuit, label);
            end
        end

        function tables(tc)
            cases = TestLogic.asCells(tc.Ref.tables);
            for i = 1:numel(cases)
                c = cases{i};
                inputs = TestLogic.cellRow(c.inputs);
                outputs = TestLogic.cellRow(c.outputs);
                columns = TestLogic.cellRow(c.columns);
                n = numel(inputs);
                minRef = TestLogic.asCells(c.min);
                dnfRef = TestLogic.asCells(c.dnf);
                for j = 1:numel(columns)
                    label = sprintf('table %d, output %d', i, j);
                    tc.verifyEqual(reshape(dw.logic.minimize(columns{j}, n), 1, []), TestLogic.cellRow(minRef{j}), label);
                    tc.verifyEqual(reshape(dw.logic.canonical(columns{j}, n), 1, []), TestLogic.cellRow(dnfRef{j}), label);
                end
                for kind = {'min', 'dnf'}
                    r = dw.logic.fromTable(inputs, outputs, columns, kind{1});
                    label = sprintf('table %d (%s)', i, kind{1});
                    tc.verifyEqual(arrayfun(@(e) dw.logic.format(e.ast), r.equations, 'UniformOutput', false), ...
                        TestLogic.cellRow(c.([kind{1} 'Formatted'])), label);
                    TestLogic.sameCircuit(tc, r.circuit, c.([kind{1} 'Circuit']), label);
                end
            end
        end

        function grayOrder(tc)
            for n = 1:6
                o = dw.logic.rowOrder(n, 'gray');
                tc.verifyEqual(numel(unique(o)), 2 ^ n);
                for k = 2:numel(o)
                    tc.verifyEqual(sum(dec2bin(bitxor(o(k), o(k - 1))) == '1'), 1);
                end
            end
        end
    end

    methods (Test)
        function barInput(tc)
            % NOT typed as ¬ ! ' becomes a bar in the field; same results as web/test/logic.test.mjs
            cases = {'Q = A ∧ ¬B ∨ C', 'Q = A ∧ ¬(B) ∨ C'; 'Q = !(A ∨ B)', 'Q = ¬(A∨B)'; ...
                'Q = (A ∧ B'')''', 'Q = ¬(A∧¬(B))'; 'Q = ¬(¬A ∧ B)', 'Q = ¬(¬(A)∧B)'};
            for i = 1:size(cases, 1)
                t = dw.logic.toBars(cases{i, 1});
                tc.verifyFalse(any(ismember(t, '¬!''')), t);
                tc.verifyEqual(dw.logic.fromBars(t), cases{i, 2});
            end
            tc.verifyEqual(dw.logic.fromBars(dw.logic.toBars('Q = A ∨ B', 'last')), 'Q = A ∨ ¬(B)');
            tc.verifyEqual(dw.logic.fromBars(dw.logic.toBars('Q = (A ∨ B)', 'last')), 'Q = ¬(A∨B)');
        end

    end

    methods (Static)
        function c = asCells(x)
            if iscell(x), c = reshape(x, 1, []); else, c = num2cell(reshape(x, 1, [])); end
        end

        function c = cellRow(x)
            if isempty(x) && ~ischar(x)
                c = cell(1, 0);
            elseif ischar(x)
                c = {x};
            elseif iscell(x)
                c = reshape(x, 1, []);
            else
                c = num2cell(reshape(x, 1, []));
            end
        end

        function sameCircuit(tc, got, want, label)
            want = dw.io.normalizeCircuit(want);
            got = dw.io.normalizeCircuit(got);
            fields = struct('inputs', {{'id', 'name', 'type', 'x', 'y'}}, 'outputs', {{'id', 'name', 'x', 'y'}}, ...
                'blocks', {{'id', 'type', 'x', 'y'}}, 'wires', {{'from', 'to'}});
            for part = fieldnames(fields).'
                g = got.(part{1});
                w = want.(part{1});
                tc.verifyEqual(numel(g), numel(w), [label ': number of ' part{1}]);
                for i = 1:min(numel(g), numel(w))
                    for f = fields.(part{1})
                        tc.verifyEqual(g{i}.(f{1}), w{i}.(f{1}), sprintf('%s: %s %d %s', label, part{1}, i, f{1}));
                    end
                    if strcmp(part{1}, 'blocks')
                        gi = 2; wi = 2;
                        if isfield(g{i}, 'inputs'), gi = g{i}.inputs; end
                        if isfield(w{i}, 'inputs'), wi = w{i}.inputs; end
                        tc.verifyEqual(gi, wi, sprintf('%s: block %d inputs', label, i));
                    end
                end
            end
            tc.verifyEqual(got.stimulus, want.stimulus, [label ': stimulus']);
            tc.verifyEqual(got.steps, want.steps, [label ': steps']);
        end
    end
end
