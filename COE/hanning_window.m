% 生成8192点汉宁窗COE文件（修正版）
clear all; close all; clc;

N = 8192;  % 窗长
n = 0:N-1;

% 汉宁窗公式（标准定义）
window = 0.5 * (1 - cos(2*pi*n/(N-1)));

% 量化到12位定点（无符号整数）
% 使用4095而不是4096，避免溢出
window_12bit = round(window * 4095);

% 确保没有超过12位的值
window_12bit(window_12bit > 4095) = 4095;
window_12bit(window_12bit < 0) = 0;

% 生成COE文件
fid = fopen('hanning_window_12bit.coe', 'w');
fprintf(fid, 'memory_initialization_radix=10;\n');  % 使用10进制更直观
fprintf(fid, 'memory_initialization_vector=\n');

% 以10进制格式输出，每行16个系数
for i = 1:N
    if i == N
        fprintf(fid, '%d;\n', window_12bit(i));
    elseif mod(i, 16) == 0  % 每行16个
        fprintf(fid, '%d,\n', window_12bit(i));
    else
        fprintf(fid, '%d, ', window_12bit(i));
    end
end

fclose(fid);

% 可视化验证
figure;
subplot(2,1,1);
plot(n, window, 'b-', 'LineWidth', 1.5);
title('原始汉宁窗 (浮点数)');
xlabel('采样点'); ylabel('幅度');
grid on;

subplot(2,1,2);
stem(n(1:100), window_12bit(1:100)/4095, 'r.', 'MarkerSize', 10);
title('量化后汉宁窗前100点 (归一化显示)');
xlabel('采样点'); ylabel('量化幅度');
grid on;

% 显示统计信息
disp('=====================================');
disp('汉宁窗COE文件生成完成');
disp(['文件保存为: hanning_window_12bit.coe']);
disp(['窗长: ', num2str(N), ' 点']);
disp(['量化位数: 12位（无符号）']);
disp(['系数范围: ', num2str(min(window_12bit)), ' ~ ', num2str(max(window_12bit))]);
disp(['实际最小值: ', num2str(min(window_12bit)/4095, '%.6f')]);
disp(['实际最大值: ', num2str(max(window_12bit)/4095, '%.6f')]);
disp('=====================================');

% 生成16进制版本的COE文件（可选）
fid_hex = fopen('hanning_window_12bit_hex.coe', 'w');
fprintf(fid_hex, 'memory_initialization_radix=16;\n');
fprintf(fid_hex, 'memory_initialization_vector=\n');

for i = 1:N
    hex_val = dec2hex(window_12bit(i), 3);  % 3位十六进制（12位）
    if i == N
        fprintf(fid_hex, '%s;\n', hex_val);
    elseif mod(i, 16) == 0
        fprintf(fid_hex, '%s,\n', hex_val);
    else
        fprintf(fid_hex, '%s, ', hex_val);
    end
end
fclose(fid_hex);
disp(['16进制版本保存为: hanning_window_12bit_hex.coe']);