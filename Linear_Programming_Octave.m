function main()
    % Головна функція для виконання програми
    clc;
    clear;

    [m, n, c, b, A] = input_parameters();

    disp(" ");
    disp("--- INPUT DATA ---");
    fprintf("Matrix of resource consumption A (%dx%d):\n", m, n);
    disp(A);
    disp("Resource availability vector b (transposed):");
    disp(b');
    disp("Profit vector c:");
    disp(c);

    if n == 2
        compute_solution(n, c, b, A);
    else
        disp("--- SOLUTION ---");
        disp("Brute force solving is supported only for n=2 variables in this version.");
    end
end

function [m, n, c, b, A] = input_parameters()
    % Функція для введення всіх параметрів задачі з перевіркою коректності
    disp("--- ENTERING PROBLEM PARAMETERS ---");

    m = [];
    while isempty(m) || ~isnumeric(m) || m <= 0 || floor(m) ~= m
        m = input("Enter the number of constraints (resources, m): ");
        if isempty(m) || ~isnumeric(m) || m <= 0 || floor(m) ~= m
            disp("Error! Enter a positive integer for m.");
        end
    end

    n = [];
    while isempty(n) || ~isnumeric(n) || n <= 0 || floor(n) ~= n
        n = input("Enter the number of variables (products, n): ");
        if isempty(n) || ~isnumeric(n) || n <= 0 || floor(n) ~= n
            disp("Error! Enter a positive integer for n.");
        end
    end

    % Введення вектора прибутків (c)
    c = zeros(1, n);
    for j = 1:n
        while true
            val = input(sprintf("Enter profit from product P%d (c%d): ", j, j));
            if isempty(val) || ~isnumeric(val)
                disp("Error! Enter a number.");
            elseif val < 0
                disp("Error! Profit must be a non-negative number.");
            else
                break;
            end
        end
        c(j) = val;
    end

    % Введення вектора запасів ресурсів (b)
    b = zeros(m, 1);
    for i = 1:m
        while true
            val = input(sprintf("Enter resource S%d availability (b%d): ", i, i));
            if isempty(val) || ~isnumeric(val)
                disp("Error! Enter a number.");
            elseif val < 0
                disp("Error! Resource availability must be a non-negative number.");
            else
                break;
            end
        end
        b(i) = val;
    end

    % Введення матриці витрат (A)
    A = zeros(m, n);
    for i = 1:m
        for j = 1:n
            while true
                val = input(sprintf("Enter resource S%d consumption for product P%d (a[%d,%d]): ", i, j, i, j));
                if isempty(val) || ~isnumeric(val)
                    disp("Error! Enter a number.");
                elseif val < 0
                    disp("Error! Resource consumption must be a non-negative number.");
                else
                    break;
                end
            end
            A(i, j) = val;
        end
    end
end

function compute_solution(n, c, b, A)
    % Функція для обчислення розв'язку методом перебору (для n=2)

    max_profit = -Inf;
    x_opt = zeros(1, n);

    % Обчислення верхньої межі для перебору.
    % Використовуємо максимальний запас b, поділений на мінімальну ненульову витрату A.
    % Це дає грубу, але достатню межу для цілочисельного перебору.
    min_A_val = min(A(A>0));
    if isempty(min_A_val) || min_A_val == 0
        % Запобігання діленню на нуль або порожній A
        max_limit = 100;
    else
        max_limit = ceil(max(b) ./ min_A_val);
    end

    disp(" ");
    disp("--- SOLUTION ---");
    
    % Перебір можливих цілочисельних значень x1 та x2
    for x1 = 0:max_limit
        for x2 = 0:max_limit
            x = [x1, x2];
            
            % Перевірка обмежень: A*x' <= b
            if all(A * x' <= b + 1e-9) % Додаємо толерантність для плаваючої коми
                profit = c * x';
                if profit > max_profit
                    max_profit = profit;
                    x_opt = x;
                end
            end
        end
    end

    disp("--- EXECUTION RESULT ---");

    if max_profit > -Inf && max_profit >= 0
        disp("Optimal solution found:");
        for j = 1:n
            fprintf("   Product P%d (x%d) = %d units.\n", j, j, x_opt(j));
        end
        fprintf("\nMaximum profit (Zmax) = %.2f\n", max_profit);
    else
        disp("Solution not found, or maximum profit is zero/negative.");
    end
end