function v = nwmrkget(options, name, default, flag)%#codegen
%% NWMRKGET Get an option from Newmark-Beta options structure
%
% V = NWMRKGET(OPTIONS, NAME, DEFAULT) gets value for options name NAME from
% options structure, or returns default DEFAULT if NAME not found.
%
% Inputs:
%
%   OPTIONS                 Structure of options of Newmark-Beta integrator.
% 
%   NAME                    Character string of option to retrieve.
% 
%   DEFAULT                 Default value to return if no option for name NAME
%                           can be found. If an option of NAME is set but it's
%                           value is empty, it is assumed non-existing and
%                           DEFAULT is returned.
% 
%   FLAG                    Flag to perform quick getting of options rather than
%                           partial matching of options names.
%
% Outputs:
%
%   V                       Value of option NAME or DEFAULT if not found.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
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
