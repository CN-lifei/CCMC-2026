%% Confidence- and Moment-Constrained Underwater Image Color Correction
clc; clear; close all;

%% 1. Select the test image folder (dialog starts from the current path)
demo_dir = fileparts(mfilename('fullpath'));
if isempty(demo_dir)
    demo_dir = pwd;
end
addpath(demo_dir);

dataset_path = uigetdir(demo_dir, 'Select the folder containing the test images');
if isequal(dataset_path, 0)
    disp('Operation cancelled by user');
    return;
end

%% 2. Scan image files
image_files = [dir(fullfile(dataset_path, '*.png'));
               dir(fullfile(dataset_path, '*.jpg'));
               dir(fullfile(dataset_path, '*.jpeg'));
               dir(fullfile(dataset_path, '*.bmp'))];
num_images = length(image_files);
if num_images == 0
    error('No image files found in the selected folder');
end

%% 3. Create output folders: mid for intermediate, final for final results
mid_output_dir   = fullfile(dataset_path, 'mid');
final_output_dir = fullfile(dataset_path, 'final');
if ~exist(mid_output_dir, 'dir'),   mkdir(mid_output_dir);   end
if ~exist(final_output_dir, 'dir'), mkdir(final_output_dir); end

fprintf('Found %d image(s)\n', num_images);
fprintf('Intermediate results will be saved to: %s\n', mid_output_dir);
fprintf('Final results will be saved to: %s\n\n', final_output_dir);

%% 4. Batch processing loop
for i = 1:num_images
    img_name = image_files(i).name;
    img_path = fullfile(dataset_path, img_name);
    [~, name, ext] = fileparts(img_name);

    fprintf('Processing (%d/%d): %s ... ', i, num_images, img_name);

    % Read the image
    try
        img = imread(img_path);
    catch
        fprintf('read failed, skipped\n');
        continue;
    end

    % Convert grayscale images to three channels
    if size(img, 3) == 1
        img = repmat(img, [1 1 3]);
    end

    % Call the core algorithm (image in, two-stage results out)
    try
        [img_mid, img_final] = CCMC(img);
    catch ME
        fprintf('algorithm failed, skipped: %s\n', ME.message);
        continue;
    end

    % Save the intermediate result
    imwrite(img_mid, fullfile(mid_output_dir, [name '_mid' ext]));
    % Save the final result
    imwrite(img_final, fullfile(final_output_dir, [name '_final' ext]));

    fprintf('done\n');
end

fprintf('\nAll images processed!\n');
fprintf('Intermediate results: %s\n', mid_output_dir);
fprintf('Final results: %s\n', final_output_dir);
