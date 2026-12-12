function ast = sumOfProducts(implicants, inputs)
%SUMOFPRODUCTS Expression from implicants ('1' = input, '0' = ¬input, '-' = absent).
if isempty(implicants)
    ast = dw.logic.node('const', 0);
    return
end
terms = cell(1, numel(implicants));
for t = 1:numel(implicants)
    imp = implicants{t};
    lits = {};
    for i = 1:numel(imp)
        if imp(i) == '1'
            lits{end + 1} = dw.logic.node('var', inputs{i}); %#ok<AGROW>
        elseif imp(i) == '0'
            lits{end + 1} = dw.logic.node('not', {dw.logic.node('var', inputs{i})}); %#ok<AGROW>
        end
    end
    if isempty(lits)
        terms{t} = dw.logic.node('const', 1);
    else
        terms{t} = dw.logic.nary('and', lits);
    end
end
if any(cellfun(@(x) strcmp(x.op, 'const'), terms))
    ast = dw.logic.node('const', 1);
else
    ast = dw.logic.nary('or', terms);
end
end
