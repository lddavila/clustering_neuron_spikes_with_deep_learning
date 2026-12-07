function [config,dir_to_save_things_to] = set_up_paths(depth_level,options)
arguments
    depth_level double
    options.get_config = false;
    options.create_dir_to_save_things_to = false;
    options.name_of_dir_to_save_things_to = "";
    options.overwrite_on_exist = false;
end
config = [];
dir_to_save_things_to = "";


if options.name_of_dir_to_save_things_to == ""
    options.create_dir_to_save_things_to = false;
    disp("Please specify a file name with 'name_of_dir_to_save_things_to' parameter to create a file")
    disp("No file will be created since no file name was specified")
end
if options.create_dir_to_save_things_to
    options.get_config = true;
end
home_dir = pwd;
for i=1:depth_level
     cd("..");
end
cd(home_dir);
addpath(genpath(fullfile(pwd,"Neural_Networks/"))); 
addpath(genpath(fullfile(pwd,"Grading_scripts")));
addpath(genpath(fullfile(pwd,"clustering-master")));
addpath(genpath(fullfile(pwd,"Utility_Functions")));

if options.get_config
    config = spikesort_config();
end

if options.create_dir_to_save_things_to
    to_create = fullfile(config.base_file_path,"Default_Results_Dir",options.name_of_dir_to_save_things_to);
    if isfolder(to_create) && ~options.overwrite_on_exist
        disp("Could not create folder as it already exists")
        disp("Please specify a new file name")
    else
        dir_to_save_things_to = create_a_file_if_it_doesnt_exist_and_ret_abs_path(to_create);
    end
end
end