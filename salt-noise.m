clc
clear all
density = 0.05;
image = imread('lena.png');
imageDouble = im2double(image);
noisyImage = imnoise(image, 'salt & pepper', density);
figure;
subplot(1,2,1);
imshow(image);
title('Original Image');

subplot(1,2,2);
imshow(noisyImage);
title('Image with Salt and Pepper Noise');
% ĞÎíÑå Ú˜Ó äæíÒí ÊæáíÏ ÔÏå ÏÑ İæáÏÑ ÈÇ äÇã ãÏäÙÑ
filename = 'noisyImage.png';
imwrite(noisyImage, filename);
disp(['Image saved as ', filename]);
%%%%%%%%%%%%%%%%%