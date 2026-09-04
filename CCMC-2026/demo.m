clc; clear; close all;

%% 1. 选择数据集文件夹
dataset_path = uigetdir('', '请选择水下图像数据集所在文件夹');
if isequal(dataset_path, 0)
    disp('用户取消操作');
    return;
end

%% 2. 扫描图像文件
image_files = [dir(fullfile(dataset_path, '*.png'));
               dir(fullfile(dataset_path, '*.jpg'));
               dir(fullfile(dataset_path, '*.jpeg'));
               dir(fullfile(dataset_path, '*.bmp'))];
num_images = length(image_files);
if num_images == 0
    error('所选文件夹未找到图像文件');
end

%% 3. 创建输出目录
mid_output_dir = fullfile(dataset_path, 'mid');   % 中间结果目录
final_output_dir = fullfile(dataset_path, 'final'); % 最终结果目录
if ~exist(mid_output_dir, 'dir'), mkdir(mid_output_dir); end
if ~exist(final_output_dir, 'dir'), mkdir(final_output_dir); end

fprintf('共找到 %d 张图像\n', num_images);
fprintf('中间结果保存至：%s\n', mid_output_dir);
fprintf('最终结果保存至：%s\n\n', final_output_dir);

%% 4. 批量处理循环
for i = 1:num_images
    img_name = image_files(i).name;
    img_path = fullfile(dataset_path, img_name);
    [~, name, ext] = fileparts(img_name);
    
    fprintf('处理中 (%d/%d): %s ... ', i, num_images, img_name);
    
    % 读取图像
    try
        img = imread(img_path);
    catch
        fprintf('读取失败，跳过\n');
        continue;
    end
    
    % 灰度图自动转三通道
    if size(img,3) == 1
        img = repmat(img, [1 1 3]);
    end
    
    % 调用核心算法（仅传入图像，返回两阶段结果）
    [img_mid, img_final] = CCMC(img);
    
    % 保存中间结果
    imwrite(img_mid, fullfile(mid_output_dir, [name '_mid' ext]));
    % 保存最终结果
    imwrite(img_final, fullfile(final_output_dir, [name '_final' ext]));
    
    fprintf('完成\n');
end

fprintf('\n全部处理完毕\n');
