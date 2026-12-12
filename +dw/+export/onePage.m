function file = onePage(build, file)
%ONEPAGE Build a document so that it fits on exactly one A4 page, then write it.
%   file = dw.export.onePage(@(scale) makeDocument(scale), file)
%   build(scale) returns an unfinished dw.export.Document made with that
%   scale. A document that runs over is shrunk as a whole (text, graphics
%   and spacing alike): first by the ratio of the space it needs, then by
%   bisection to the largest scale that still fits on one page.
doc = build(1);
if numel(doc.Pages) <= 1
    file = doc.finish(file);
    return
end
perPage = (doc.Height - doc.Margin.top - doc.Margin.bottom) * doc.Scale;   % mm on paper
hi = 1;
lo = 0.5;            % smaller than half size is no longer readable on paper
guess = max(lo, min(0.98, 0.98 * perPage / doc.used()));
delete(doc);
best = [];
for round = 1:6
    doc = build(guess);
    if numel(doc.Pages) <= 1
        if ~isempty(best)
            delete(best);
        end
        best = doc;
        lo = guess;
    else
        delete(doc);
        hi = guess;
    end
    if hi - lo < 0.02 && ~isempty(best)
        break
    end
    if isempty(best)
        guess = max(lo, guess * 0.92);
    else
        guess = (lo + hi) / 2;
    end
end
if isempty(best)
    % does not fit even at half size (e.g. own circuits with 6 inputs and a
    % 64-row truth table): stay readable and continue on a second page
    best = build(lo);
end
file = best.finish(file);
end
