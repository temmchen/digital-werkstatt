function T = table(circuit)
%TABLE Truth table of a circuit without memory (up to 6 inputs) as a MATLAB table.
%   dw.table(c)          prints the table
%   T = dw.table(c)      returns it
%   See also dw.load, dw.run, dw.show.
if ischar(circuit) || isstring(circuit)
    circuit = dw.load(circuit);
end
tt = dw.exercise.truthTable(circuit);
if ~tt.valid
    error('dw:table:notCombinational', ...
        'A truth table exists only for circuits without flip-flops, counters and feedback, with at most 6 inputs.');
end
names = matlab.lang.makeValidName([tt.inputNames, tt.outputNames]);
names = matlab.lang.makeUniqueStrings(names);
T = array2table([tt.in, tt.out], 'VariableNames', names);
if nargout == 0
    disp(T)
    clear T
end
end
