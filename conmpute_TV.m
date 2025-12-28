function [fTV, gradTV] =conmpute_TV(x)
epsilon = 10^-5;
[rows, cols] = size(x);
dux = zeros(rows, cols);
duy = zeros(rows, cols);
dux(:, 1:end-1) = x(:, 2:end) - x(:, 1:end-1);
duy(1:end-1, :) = x(2:end, :) - x(1:end-1, :);

% Compute squared differences
du1_sq = dux.^2;
du2_sq = duy.^2;

% Compute total variation
fTV = sum(sum(sqrt(du1_sq + du2_sq + epsilon)));

gradTV = zeros(rows, cols);

for i = 1:rows
    for j = 1:cols
        % Compute gradient for each pixel
        if i > 1 && j>1
            gradTV(i, j) = gradTV(i, j) + ...
                2 * (x(i, j) - x(i-1, j)) / sqrt((x(i, j) - x(i-1, j))^2 + (x(i, j) - x(i, j-1))^2 + epsilon);
        end
        if j > 1 && i>1
            gradTV(i, j) = gradTV(i, j) + ...
                2 * (x(i, j) - x(i, j-1)) / sqrt((x(i, j) - x(i-1, j))^2 + (x(i, j) - x(i, j-1))^2 + epsilon);
        end
        if i < rows && j>1
            gradTV(i, j) = gradTV(i, j) - ...
                2 * (x(i+1, j) - x(i, j)) / sqrt((x(i+1, j) - x(i, j))^2 + (x(i+1, j) - x(i+1, j-1))^2 + epsilon);
        end
        if j < cols && i<rows
            gradTV(i, j) = gradTV(i, j) - ...
                2 * (x(i, j+1) - x(i, j)) / sqrt((x(i, j+1) - x(i, j))^2 + (x(i+1, j+1) - x(i, j+1))^2 + epsilon);
        end
    end
end


