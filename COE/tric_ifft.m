% 验证不同相位设置的效果
f0 = 100e3;
t = 0:1/50e6:10/f0; % 10个周期

% 原始三角波（5个谐波）
harmonics = [1, 3, 5, 7, 9];
amplitudes = [1, -1/9, 1/25, -1/49, 1/81];

% 情况1：所有相位0
sig1 = zeros(size(t));
for i = 1:5
    sig1 = sig1 + amplitudes(i) * sin(2*pi*harmonics(i)*f0*t);
end

% 情况2：所有相位90度（您的设置）
sig2 = zeros(size(t));
for i = 1:5
    sig2 = sig2 + amplitudes(i) * sin(2*pi*harmonics(i)*f0*t + pi/2);
end

% 情况3：线性相位（时移）
sig3 = zeros(size(t));
phase_shifts = [pi/2, 3*pi/2, 5*pi/2, 7*pi/2, 9*pi/2]; % 对应时移
for i = 1:5
    sig3 = sig3 + amplitudes(i) * sin(2*pi*harmonics(i)*f0*t + phase_shifts(i));
end

figure;
subplot(3,1,1);
plot(t, sig1);
title('原始三角波');

subplot(3,1,2);
plot(t, sig2);
title('所有谐波90度相移（您的设置）');

subplot(3,1,3);
plot(t, sig3);
title('线性相位（时移）');

% 检查sig3是否是sig1的时移版本
figure;
plot(t, sig1, 'b', t - 1/(4*f0), sig1, 'r--', t, sig3, 'g:');
legend('原始', '时移T/4', '线性相位结果');