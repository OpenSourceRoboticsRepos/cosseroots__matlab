function v = nwmrkget(options, name, default, flag)%#codegen
%% NWMRKGET
%
% V = NWMRKGET(OPTIONS, NAME, DEFAULT)
%
% Inputs:
%
%   OPTIONS                 Description of argument OPTIONS
% 
%   NAME                    Description of argument NAME
% 
%   DEFAULT                 Description of argument DEFAULT
% 
%   FLAG                    Description of argument FLAG
%
% Outputs:
%
%   V                       Description of argument V



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-28
% Changelog:
%   2022-02-28
%       * Initial release



%% Parse arguments

% NWMRKGET(OPTIONS, NAME, DEFAULT)
% NWMRKGET(OPTIONS, NAME, DEFAULT, FLAG)
narginchk(3, 4);

% V = NWMRKGET(___)
nargoutchk(0, 1);

% NWMRKGET(OPTIONS, NAME, DEFAULT)
if nargin < 4 || isempty(flag)
  flag = [];
end



%% Algorithm

% Since this function is just a wrapper around `OPTSGET`, pass along to it
v = optsget(options, name, default, flag);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
