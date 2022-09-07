function [k, q] = nwmrkfinalize(u, udot, uddot, options)
%% NWMRKFINALIZE
%
% [XK, XE] = NWMRKFINALIZE(U, UDOT, UDDOT)
%
% [XK, XE] = NWMRKFINALIZE(U, UDOT, UDDOT, OPTIONS)
%
% Inputs:
%
%   U                       Description of argument U
% 
%   UDOT                    Description of argument UDOT
% 
%   UDDOT                   Description of argument UDDOT
% 
%   OPTIONS                 Description of argument OPTIONS
%
% Outputs:
%
%   XK
%
%   XE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-04
%       * Initial release



%% Parse arguments

% NWMRKFINALIZE(U, UDOT, UDDOT)
% NWMRKFINALIZE(U, UDOT, UDDOT, OPTIONS)
narginchk(3, 4);

% [XK, XE] = NWMRKFINALIZE(___)
nargoutchk(2, 2);

% NWMRKFINALIZE(U, UDOT, UDDOT)
if nargin < 4 || isempty(options)
  options = struct();
end



%% Algorithm

% Put time from rows into columns
u     = transpose(u);
udot  = transpose(udot);
uddot = transpose(uddot);

% Kinematic solution
k = makestate( ...
    'kinematics' ...
  ,     u(1:7,:) ...
  ,  udot(1:6,:) ...
  , uddot(1:6,:) ...
);

% Elastic coordinates solution
q = makestate( ...
    'joint' ...
  ,     u(8:end,:) ...
  ,  udot(7:end,:) ...
  , uddot(7:end,:) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
