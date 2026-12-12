classdef TestScripts < matlab.unittest.TestCase
    %TESTSCRIPTS Script interface (dw.load, dw.run, dw.show, dw.table) and all example scripts.

    properties (TestParameter)
        script = TestScripts.listScripts();
    end

    methods (Static)
        function files = listScripts()
            root = fileparts(fileparts(mfilename('fullpath')));
            listing = [dir(fullfile(root, 'examples', 'de', '*.m')); dir(fullfile(root, 'examples', 'fr', '*.m'))];
            files = fullfile({listing.folder}, {listing.name});
        end
    end

    methods (TestClassSetup)
        function addRoot(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (Test)
        function threeLines(tc)
            c = dw.load('3_selbsthaltung');
            r = dw.run(c, 'S', '0100011000', 'R', '0001001010');
            tc.verifyEqual(dw.sim.signalString(r, 'Q1'), '0110010000');
            r2 = dw.run(c, 'I1', '0100011000', 'I2', '0001001010');
            tc.verifyEqual(r2.matrix, r.matrix);
            fig = dw.show(r);
            tc.addTeardown(@() delete(fig));
            tc.verifyClass(fig, 'matlab.ui.Figure');
        end

        function exerciseAndErrors(tc)
            c = dw.load('3.2');
            tc.verifyNotEmpty(c.blocks);
            tc.verifyError(@() dw.run(c, 'X', '01'), 'dw:run:unknownInput');
            tc.verifyError(@() dw.run(c, 'S', '0a1'), 'dw:run:badPattern');
            tc.verifyError(@() dw.load('gibtsnicht'), 'dw:load:notFound');
            tc.verifyError(@() dw.table(c), 'dw:table:notCombinational');
            T = dw.table('1_und_oder_nicht');
            tc.verifyEqual(height(T), 4);
        end

        function exampleRuns(tc, script)
            folder = tempname;
            mkdir(folder);
            tc.addTeardown(@() rmdir(folder, 's'));
            here = cd(folder);
            tc.addTeardown(@() cd(here));
            before = findall(groot, 'Type', 'figure');
            tc.addTeardown(@() delete(setdiff(findall(groot, 'Type', 'figure'), before)));
            % run a copy in the temporary folder: run() changes to the script's own
            % folder, and the PDFs the examples write must not land in the repository
            [~, name] = fileparts(script);
            copy = fullfile(folder, [name '.m']);
            copyfile(script, copy);
            evalc('run(copy)');
            tc.verifyEmpty(dir(fullfile(fileparts(script), '*.pdf')), 'no files written next to the example scripts');
            tc.verifyNotEmpty(setdiff(findall(groot, 'Type', 'figure'), before), 'the script shows a window');
        end
    end
end
