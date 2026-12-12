function def = counterUp()
%COUNTERUP Block definition: up counter (C = clock, R = level reset with priority).
def = counterCore('counter_up', +1);
end
