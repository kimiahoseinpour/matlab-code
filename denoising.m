function [fx,gx] = denoising(x, noisy_image)


fi=0.01;
[fTV, gradTV] = conmpute_TV(x);
fx = norm(x-noisy_image)^2+fi*fTV;
gx = 2*(x-noisy_image)+fi*gradTV;

end