function startup()
%% STARTUP initializes this project



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-09-20
% Changelog:
%   2021-09-20
%       * Initial release



%% Fire up this project

% Add project's directories to MATLAB's search path
p = mtl_projpath();
addpath(p{:});



%% Load dependencies

% Find project root directory and create a cleanup object
mlp = mlproject();
coBack = onCleanup(@() cd(mlp));

% Definition of dependencies
deps = {'ed-geo'};

% Loop over all dependencies
for idep = 1:numel(deps)
  try
    wd(deps{idep});
    startup();
    
  catch me
    warning(me.identifier, '%s', me.message);
    
  end
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
