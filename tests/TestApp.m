classdef TestApp < matlab.unittest.TestCase
    %TESTAPP Smoke test of the app: every area is opened and used through its methods (no mouse gestures).

    properties
        App
        Folder
    end

    methods (TestMethodSetup)
        function start(tc)
            addpath(fileparts(fileparts(mfilename('fullpath'))));
            tc.Folder = tempname;
            mkdir(tc.Folder);
            tc.App = DigitalWerkstatt('Visible', false, 'DataFolder', tc.Folder);
            tc.addTeardown(@() rmdir(tc.Folder, 's'));
            tc.addTeardown(@() delete(tc.App));
        end
    end

    methods (Test)
        function allTabsOpenQuickly(tc)
            tabs = {'workbench', 'logic', 'workshop', 'exercises', 'export', 'workbench'};
            for i = 1:numel(tabs)
                tc.App.selectTab(tabs{i});
                drawnow
                tc.verifyEqual(tc.App.currentTab(), tabs{i});
            end
        end

        function findEquation(tc)
            % task "find": the diagram is given, the equation is checked step by step
            ex = tc.App.Exercises;
            tc.App.selectTab('exercises');
            ex.select('2.9');
            drawnow
            ex.enterEquation('Q = E ∧ S');
            [p, m] = ex.check();
            tc.verifyLessThan(p, m);
            ex.enterEquation('Q = E ∧ !S');
            [p, m] = ex.check();
            tc.verifyEqual(p, m);
            ex.enterEquation(['Q = E ∧ S' char(773)]);      % S with a bar is NOT S as well
            [p, m] = ex.check();
            tc.verifyEqual(p, m);
            ex.showSolution();
            tc.verifyEqual(ex.FindText, ['Q = E ∧ S' char(773)]);   % NOT shown as a bar in the field
        end

        function switchingFunction(tc)
            lv = tc.App.Logic;
            tc.App.selectTab('logic');
            lv.setMode('equation');
            lv.setText('S = A ⊕ B; C = A ∧ B');
            tc.verifyTrue(lv.generate());
            tc.verifyEqual(lv.Result.table.out, [0 0; 1 0; 1 0; 0 1]);
            tc.verifyEqual({lv.Result.lines.min}, {'A ∧ ¬B ∨ ¬A ∧ B', 'A ∧ B'});
            % run through the table: every step shows the row of the sequence
            lv.setOrder('gray');
            for k = 0:3
                lv.go(k);
                drawnow
                tc.verifyEqual(lv.K, k);
            end
            lv.go(99);
            tc.verifyEqual(lv.K, 3);
            lv.play();
            lv.stop();
            % errors are shown, not thrown
            lv.setText('Q = A ∧');
            tc.verifyFalse(lv.generate());
            tc.verifyNotEmpty(lv.Message);
            % truth table -> simplified equation and circuit
            lv.setMode('table');
            lv.resizeSpec(3, 1);
            lv.clearTable();
            for r = [2 4 6 7 8]
                lv.setCell(r, 1, '1');
            end
            lv.setCell(1, 1, 'x');
            tc.verifyTrue(lv.generate());
            tc.verifyEqual({lv.Result.lines.min}, {'A ∧ B ∨ C'});
            tt = dw.exercise.truthTable(lv.Result.circuit);
            tc.verifyEqual(tt.out.', [0 1 0 1 0 1 1 1]);
            % into the workshop and back
            lv.openInWorkshop();
            tc.verifyEqual(tc.App.currentTab(), 'workshop');
            tc.verifyTrue(tc.App.Workshop.toLogic());
            tc.verifyEqual(tc.App.currentTab(), 'logic');
            tc.verifyEqual(lv.Result.origin, 'circuit');
        end

        function workbenchAllBlocks(tc)
            wb = tc.App.Workbench;
            types = fieldnames(dw.sim.registry());
            for i = 1:numel(types)
                wb.setType(types{i});
                sim = wb.Sim;
                for n = 1:numel(sim.Circuit.inputs)
                    if strcmp(sim.Circuit.inputs{n}.type, 'switch')
                        sim.toggleInput(n);
                    else
                        sim.pressInput(n);
                    end
                end
                drawnow
                tc.verifyGreaterThan(sim.Steps, 0, types{i});
            end
            wb.setType('and');
            wb.setBlock(struct('id', 'B1', 'type', 'and', 'inputs', 3, 'negated', 2));
            tc.verifyNumElements(wb.Sim.Circuit.inputs, 3);
            wb.Sim.toggleInput(1);
            wb.Sim.toggleInput(3);
            tc.verifyEqual(wb.Sim.signal('Q1'), '001');
        end

        function inputTogglesAreFast(tc)
            sim = tc.App.Workbench.Sim;
            sim.toggleInput(1);
            drawnow
            % median of single clicks: robust against a busy computer (CI, MATLAB Online)
            times = zeros(1, 11);
            for i = 1:11
                t = tic;
                sim.toggleInput(mod(i, 2) + 1);
                drawnow limitrate
                times(i) = toc(t);
            end
            tc.verifyLessThan(median(times), 0.25);
        end

        function modes(tc)
            sim = tc.App.Workbench.Sim;
            sim.setMode('plan');
            sim.togglePlanCell(1, 2);
            sim.togglePlanCell(2, 2);
            q = sim.signal('Q1');
            tc.verifyEqual(q(1:4), '0010');
            sim.setMode('run');
            sim.toggleRun();
            sim.tick();
            sim.pause();
            sim.setMode('step');
            sim.stepClicked();
            tc.verifyGreaterThan(sim.Steps, 0);
        end

        function workshopEditing(tc)
            app = tc.App;
            ws = app.Workshop;
            app.selectTab('workshop');
            ws.newCircuit();
            ws.place('input', [0 2]);
            ws.place('input', [0 4]);
            ws.place('and', [8 2]);
            ws.place('output', [16 3]);
            tc.verifyNumElements(ws.Circuit.blocks, 1);
            ws.place('or', [8 2]);                       % occupied: refused
            tc.verifyNumElements(ws.Circuit.blocks, 1);
            ws.connect('I1', 'B1.1');
            ws.connect('I2', 'B1.2');
            ws.connect('B1', 'Q1');
            messages = ws.check();
            tc.verifyEqual(messages, {app.t('workshop.msgOk')});
            tt = ws.showTruthTable();
            tc.verifyEqual(tt.out.', [0 0 0 1]);
            ws.undo();
            tc.verifyNumElements(ws.Circuit.wires, 2);
            ws.redo();
            tc.verifyNumElements(ws.Circuit.wires, 3);
            ws.setMode('sim');
            ws.Sim.toggleInput(1);
            ws.Sim.toggleInput(2);
            tc.verifyEqual(ws.Sim.signal('Q1'), '001');
            ws.setMode('edit');
            file = fullfile(tc.Folder, 'c.json');
            ws.saveFile(file);
            before = ws.Circuit;
            ws.newCircuit();
            ws.loadFile(file);
            tc.verifyEqual(jsonencode(ws.Circuit), jsonencode(before));
            tc.verifyTrue(isfile(fullfile(tc.Folder, 'DigitalWerkstatt-autosave.json')));
            ws.canvasClicked([8.5 3]);
            tc.verifyEqual(ws.Selected, 'B1');
            ws.deleteSelected();
            tc.verifyEmpty(ws.Circuit.blocks);
            tc.verifyEmpty(ws.Circuit.wires);
        end

        function everyExercise(tc)
            app = tc.App;
            exs = app.Exercises;
            app.selectTab('exercises');
            items = dw.exercise.list();
            for i = 1:numel(items)
                exs.select(items(i).id);
                ex = exs.Current;
                drawnow limitrate
                if ~isempty(ex.task.draw) || ~isempty(ex.task.counters) || ex.task.table
                    [p0, m0] = exs.check();
                    tc.verifyLessThan(p0, m0, items(i).id);
                    exs.showSolution();
                    [p, m] = exs.check();
                    tc.verifyEqual(p, m, items(i).id);
                else
                    exs.openInWorkshop();
                    if ex.task.build || ~isempty(ex.task.faulty)
                        res = app.Workshop.checkExercise();
                        tc.verifyFalse(res.passed, items(i).id);
                        app.Workshop.loadCircuit(ex.circuit, app.Workshop.Context);
                        res = app.Workshop.checkExercise();
                        tc.verifyTrue(res.passed, items(i).id);
                    end
                    app.Workshop.leaveExercise();
                end
            end
        end

        function exports(tc)
            app = tc.App;
            view = app.ExportView;
            kinds = {'protocol', 'worksheet', 'solution', 'diagramPdf', 'diagramPng', 'csv', 'tikz', 'circuitJson'};
            app.Workbench.Sim.toggleInput(1);
            app.Exercises.select('3.2');
            app.Workshop.loadCircuit(dw.exercise.load('4.1').circuit);
            sources = {'workbench', 'exercise', 'workshop'};
            for s = 1:numel(sources)
                view.setSource(sources{s});
                for i = 1:numel(kinds)
                    [~, ~, ext] = fileparts(view.defaultName(kinds{i}));
                    file = fullfile(tc.Folder, sprintf('%s_%s%s', sources{s}, kinds{i}, ext));
                    view.run(kinds{i}, file);
                    info = dir(file);
                    tc.verifyGreaterThan(info.bytes, 10, file);
                end
            end
            file = app.Exercises.exportPdf('result', fullfile(tc.Folder, 'result.pdf'));
            tc.verifyTrue(isfile(file));
        end

        function languageAndLevels(tc)
            app = tc.App;
            app.setLanguage('fr');
            tc.verifyEqual(app.t('tab.workbench'), 'Établi');
            app.setLevelNames('LH');
            app.setPresentation(true);
            app.selectTab('workshop');
            drawnow
            app.setPresentation(false);
            app.setLanguage('de');
            app.setLevelNames('01');
            tc.verifyEqual(app.t('tab.workbench'), 'Werkbank');
        end
    end
end
