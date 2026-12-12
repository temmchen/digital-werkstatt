classdef Translator < handle
    %TRANSLATOR Texts from shared/i18n/<code>.json; a new language is one more file there.
    %   tr = dw.i18n.Translator('fr');  tr.t('pdf.page', 1, 3)
    %   Placeholders {1}, {2}, ... are replaced by the extra arguments.

    properties (SetAccess = private)
        Language = 'de'
        Texts = struct()
    end

    methods
        function obj = Translator(code)
            if nargin < 1
                code = 'de';
            end
            obj.setLanguage(code);
        end

        function setLanguage(obj, code)
            file = fullfile(dw.root(), 'shared', 'i18n', [code '.json']);
            if ~isfile(file)
                error('dw:i18n:unknownLanguage', 'No language file for "%s".', code);
            end
            obj.Texts = jsondecode(fileread(file));
            obj.Language = code;
        end

        function str = t(obj, key, varargin)
            node = obj.Texts;
            parts = strsplit(key, '.');
            for i = 1:numel(parts)
                if isstruct(node) && isfield(node, parts{i})
                    node = node.(parts{i});
                else
                    node = ['[' key ']'];
                    break
                end
            end
            str = char(node);
            for i = 1:numel(varargin)
                value = varargin{i};
                if isnumeric(value)
                    value = sprintf('%d', value);
                end
                str = strrep(str, sprintf('{%d}', i), char(value));
            end
        end

        function str = pick(obj, value)
            %PICK Text of a bilingual field ({"de": ..., "fr": ...}) in the current language.
            if isstruct(value)
                if isfield(value, obj.Language)
                    str = value.(obj.Language);
                else
                    names = fieldnames(value);
                    str = value.(names{1});
                end
            else
                str = value;
            end
            if iscell(str)
                str = reshape(str, 1, []);
            elseif isstring(str)
                str = char(str);
            end
        end
    end

    methods (Static)
        function codes = available()
            listing = dir(fullfile(dw.root(), 'shared', 'i18n', '*.json'));
            codes = sort(erase({listing.name}, '.json'));
        end
    end
end
