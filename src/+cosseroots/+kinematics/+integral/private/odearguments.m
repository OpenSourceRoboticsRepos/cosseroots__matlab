function [options, sensitivity] = odearguments(defaults, options)
%% ODEARGUMENTS
%
% Inputs:
%
%   DEFAULTS                Description of argument DEFAULTS
% 
%   OPTIONS                 Description of argument OPTIONS
%
% Outputs:
%
%   OPTIONS                 Description of argument OPTIONS
% 
%   SENSITIVITY             Description of argument SENSITIVITY



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-09
% Changelog:
%   2022-02-09
%       * Fix use of wrong `MERGESTRUCT` function
%   2022-02-07
%       * Initial release



%% Parse arguments

% ODEARGUMENTS(DEFAULTS, OPTIONS)
narginchk(2, 2);

% [OPTIONS, SENSITIVITY] = ODEARGUMENTS(___)
nargoutchk(2, 2);



%% Algorithm

% Merge default options with user-provided options
options = mergestructs(defaults, options);

% Default value for `Sensitivity`
sensitivity = false;

% If `Sensitivity` option is set, get it
if isfield(options, 'Sensitivity')
  sensitivity = options.Sensitivity;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
