classdef TestI18n < matlab.unittest.TestCase
    %TESTI18N Every text key exists in every language file.

    methods (TestClassSetup)
        function addRoot(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (Test)
        function sameKeysInAllLanguages(testCase)
            codes = dw.i18n.Translator.available();
            testCase.verifyTrue(all(ismember({'de', 'fr'}, codes)));
            reference = TestI18n.keys(dw.i18n.Translator('de').Texts, '');
            for i = 1:numel(codes)
                keys = TestI18n.keys(dw.i18n.Translator(codes{i}).Texts, '');
                testCase.verifyEmpty(setdiff(reference, keys), ['missing in ' codes{i}]);
                testCase.verifyEmpty(setdiff(keys, reference), ['only in ' codes{i}]);
            end
        end

        function placeholders(testCase)
            tr = dw.i18n.Translator('fr');
            testCase.verifyEqual(tr.t('pdf.page', 2, 5), 'Page 2 sur 5');
            testCase.verifyEqual(tr.t('no.such.key'), '[no.such.key]');
        end
    end

    methods (Static)
        function list = keys(node, prefix)
            list = {};
            names = fieldnames(node);
            for i = 1:numel(names)
                key = [prefix names{i}];
                if isstruct(node.(names{i}))
                    list = [list, TestI18n.keys(node.(names{i}), [key '.'])]; %#ok<AGROW>
                else
                    list{end + 1} = key; %#ok<AGROW>
                end
            end
        end
    end
end
