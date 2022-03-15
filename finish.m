function finish()
%% FINISH initializes this project



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-15
% Changelog:
%   2022-03-15
%       * Add loading dependencies to startup script
%   2022-01-31
%       * Fix removing of paths in incorrect order
%   2021-09-20
%       * Initial release



%% Shut down this project

% Remove project's dependencies' paths to MATLAB's search path
p = mtl_depspath();
cellfun(@(dp) run(fullfile(dp, 'finish.m')), p(end:-1:1));

% Remove project's directories to MATLAB's search path
p = mtl_projpath();
addpath(p{end:-1:1});


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
