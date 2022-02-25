function [un, udotn, uddotn] = nwmrkstep(t, u, udot, uddot, options)
%% NWMRKSTEP Perform one Newmark-Beta time step
%
% [UN, UDOTN, UDDOTN] = NWMRKSTEP(T, U, UDOT, UDDOT)
%
% [___] = NWMRKSTEP(___, OPTIONS)
%
% Inputs:
%
%   T                       Description of argument T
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
%   UN                      Description of argument UN
% 
%   UDOTN                   Description of argument UDOTN
% 
%   UDDOTN                  Description of argument UDDOTN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-24
% Changelog:
%   2022-02-24
%       * Initial release



%% Parse arguments

% NWMRKSTEP(T, U, UDOT, UDDOT)
% NWMRKSTEP(T, U, UDOT, UDDOT, OPTIONS)
narginchk(4, 5);

% [UN, UDOTN, UDDOTN] = NWMRKSTEP(___)
nargoutchk(3, 3);

% NWMRKSTEP(T, U, UDOT, UDDOT)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Algorithm



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
