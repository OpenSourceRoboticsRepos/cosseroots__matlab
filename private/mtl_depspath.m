function p = mtl_depspath()
%% MTL_DEPSPATH returns the paths to the projects' dependencies
%
% Outputs:
%
%   P                   1xN cell array of paths needed to be added to MATLAB's
%                       search path



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-15
% Changelog:
%   2022-03-15
%       * Initial release



%% Build all paths

% Base directory
b = fullfile(fileparts(mfilename('fullpath')), '..', '.dependencies');

% Parsed base directory
chPath = char(java.io.File(b).getCanonicalPath());

% All paths to add
p = { ...
    fullfile(chPath, 'philipptempel', 'matlab-tooling') ...
  , fullfile(chPath, 'eco-design', 'geometry') ...
};


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
