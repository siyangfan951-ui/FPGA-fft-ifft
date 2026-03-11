%---------------------------------%
width=12;       %设置rom的位宽（保持不变）
depth=8192;     %设置rom的深度（保持不变）
%---------------------------------%

x=linspace(0,2*pi,depth);       %在一个周期内产生depth个采样点
% 生成-1~1标准三角波
y_tri = zeros(1, depth);
for i = 1:depth
    x_val = x(i);
    if x_val <= pi              % 0~π：线性上升（-1 → +1）
        y_tri(i) = (2/pi)*x_val - 1;
    else                        % π~2π：线性下降（+1 → -1）
        y_tri(i) = 1 - (2/pi)*(x_val - pi);
    end
end

% 核心修改：生成12位有符号整数（-2047~+2047）
y_tri=round(y_tri*(2^(width-1)-1));       

plot(x,y_tri);                  %绘制有符号三角波波形
title('12位8192深度有符号三角波');xlabel('相位');ylabel('有符号数值(-2047~+2047)');

% 写入COE文件（路径与原代码一致，可自行修改）
fid = fopen('C:\Users\lenovo\OneDrive\Desktop\graduation_prj\diploma_prj\COE\s_tri_wave_12bit.coe','wt');
fprintf(fid,'memory_initialization_radix = 10;\nmemory_initialization_vector = ');
for i = 1 : depth
    if mod(i-1,8) == 0 
        fprintf(fid,'\n');
    end
    fprintf(fid,'%6d,',y_tri(i));
end
fclose(fid);                    
disp('12位有符号三角波COE文件生成完成！');