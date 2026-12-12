function def = counterDown()
%COUNTERDOWN Block definition: down counter (C = clock, R = level reset with priority).
def = counterCore('counter_down', -1);
end
