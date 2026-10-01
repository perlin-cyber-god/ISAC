function setupPaths()
%SETUPPATHS Add all project source folders to the MATLAB/Octave path.
    root = fileparts(mfilename('fullpath'));
    addpath(genpath(fullfile(root, 'src')));
    addpath(fullfile(root, 'tests'));
end
