clc
clear all
image = imread('lena.png');
imageDouble = im2double(image);
%density = 0.5;
%imageDouble = imnoise(imageDouble, 'salt & pepper', density);
sigma = 1.5;
h = fspecial('gaussian', [5 5], sigma);
blurredImage = imfilter(imageDouble, h, 'replicate');
figure;
subplot(1,2,1);
imshow(image);
title('Original Image');

subplot(1,2,2);
imshow(blurredImage);
title('Blurred Image with Gaussian Blur');
