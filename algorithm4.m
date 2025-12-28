clc
clear all
close all
% imagein= imread('Cameraman.jpg');
% imagein= imread('House.jpg');
% imagein= imread('Lake.jpg');
 imagein= imread('Lena.jpg');
% imagein= imread('Mandrill.jpg');
% imagein= imread('Peppers.jpg');
% imagein= imread('ResolutionChart.jpg');

imagein= rgb2gray(imagein);
imshow(imagein)
imageIn=double(imagein)/255;
%cropRect= [30, 30, 256, 256];
%imageIn= imcrop(imageIn,cropRect);

%imageIn=imresize(imageIn,0.5);


noise_std=20;
noisy_image=imnoise(imageIn,"gaussian", 0, (noise_std/255)^2);
noisy_image=noisy_image(:);
[rows, cols] = size(imageIn);
s=[rows, cols];
n=rows*cols;
x0 = rand(n, 1);
imshow(reshape(x0,size(imageIn)));

fi=0.1;
b=zeros(n, 1); % Lower bound for box constraints
a = ones(n,1);  % Upper bound for box constraints
box_lower=a;
box_upper=b;

tolerance = 1e-6;        % Convergence tolerance
max_iter = 500;          % Maximum iterations
alpha = 0.1;             % Step size


C_1 = 0.2;
C_2 = 0.05;
epsilon = 10^(-7);
m_b = n+ 3;
Lambda_min = 10^(-8);
sigma=.01;
k = 0;
T=1;

% Compute lambda_max
lambda_max = max(max(abs(x0 - box_lower)), max(abs(x0 - box_upper)));

xk = x0;


% Quasi-Secant Optimization Loop
evals_history = [];      % To store number of function evaluations per iteration
time_history = [];       % To store time taken per iteration
local_minima = [];       % To store local minima found
Q_k = [];               % Store quasi-secant vectors
startcputime=cputime;
    % Step 1: Compute lambda_k
    lambda_k = alpha^k * lambda_max;
    if lambda_k < Lambda_min
       T=0;   
       opt=xk;
    end
    % Step 2.1: Randomly select d0 in S1 and set m := 0
    m = 0;
    dm = randn(n, 1);
    dm = dm / norm(dm);
    ym = xk + lambda_k * dm;
while  (k <=max_iter) && (T==1)
   [fm, vm]= denoising(ym,noisy_image);
   %[fm, vm]= Ackely(ym, n); % Define subgradient_f for your function
    if m == 0
           Q_k = vm;
    else
           Q_k = [Q_k, vm];
    end


% Step 2.3: Solve quadratic programming problem

    H = Q_k' * Q_k;                   % Quadratic term (must be positive definite)
    f = [];                  % Linear term (note the sign change for minimization)

    % Define the inequality constraints (Q_k * x <= b)
    Aineq = [];              % No inequality constraints
    bineq = [];

    % Define the equality constraints (Aeq * x = beq)
    [z,u]=size(H);
    Aeq = ones(1, z);
    beq = 1;

% Define the bounds (lb <= x <= ub)
lb = zeros(z, 1);        % Lower bounds
ub = ones(z, 1);         % Upper bounds

% Solve the quadratic programming problem
options = optimoptions('quadprog', 'Display', 'iter');
[x, fval, exitflag, output]= quadprog(H, f, Aineq, bineq, Aeq, beq, lb, ub, [], options);
v_bar = Q_k*x;

% Step 2.4: Stopping criterion for inner loop
     if norm(v_bar) <= epsilon
         k = k + 1;
         lambda_k = alpha^k * lambda_max;
         opt=xk;
         T=0;
         if lambda_k < Lambda_min
            T=0;
            opt=xk;
         end 
     else 
         m=m+1;
         dm = -v_bar / norm(v_bar);
         zk=xk + lambda_k * dm;
         [fm2,gm2]=denoising(zk,noisy_image);
         [fm1,gm1]=denoising(xk,noisy_image);
         %[fm2,gm2]=Ackely(zk,n);
         %[fm1,gm1]=Ackely(xk,n);
         if fm2 - fm1 <= -C_1 * lambda_k * norm(v_bar)
             h = 1;
             zk=xk + h*dm;
             [fm2,gm2]=denoising(zk, noisy_image);
             %[fm2,gm2]=Ackely(zk);
             while fm2-fm1> -C_2 * h * norm(v_bar) 
                  h=sigma*h;
                  zk=xk + h*dm;
                  [fm2,gm2]=denoising(zk, ops);
                  %[fm2,gm2]=Ackely(zk,n);
             end
              h=max(h,lambda_k);
              xk = xk + h * dm;
              imshow(reshape(xk,size(imageIn)))
              m=m+1;
              dm=rand(n,1);
              dm=dm/norm(dm);
              ym = xk + lambda_k * dm;
              k=k+1;
          else
                m = m + 1;
                if m > m_b
                    T=0;
                    opt=xk;
                else
                    k=k+1;
                    ym = xk + lambda_k * dm;

                end
         end
     end
end
elapsedcputime=cputime-startcputime;
fprintf('CPU time:%.2f \n', elapsedcputime);
hh=reshape(xk,size(imageIn));
[p2]=psnr(hh,imageIn);
fprintf('PSNR:%.2f \n', p2);
[p2]=ssim(hh,imageIn);
fprintf('SSIM:%.6f \n', p2);

 