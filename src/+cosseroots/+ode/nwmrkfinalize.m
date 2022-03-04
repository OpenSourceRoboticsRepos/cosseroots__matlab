function [g0, qe, eta0, qedot, eta0dot, qeddot] = nwmrkfinalize(u, udot, uddot, options)
%% NWMRKFINALIZE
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
%   G0                      Description of argument G0
% 
%   QE                      Description of argument QE
% 
%   ETA0                    Description of argument ETA0
% 
%   QEDOT                   Description of argument QEDOT
% 
%   ETA0DOT                 Description of argument ETA0DOT
% 
%   QEDDOT                  Description of argument QEDDOT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-04
% Changelog:
%   2022-03-04
%       * Initial release



%% Parse arguments

% [G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT] = NWMRKFINALIZE(U, UDOT, UDDOT)
% [G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT] = NWMRKFINALIZE(U, UDOT, UDDOT, OPTIONS)
narginchk(3, 4);

% [G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT] = NWMRKFINALIZE(___)
nargoutchk(6, 6);

% [G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT] = NWMRKFINALIZE(U, UDOT, UDDOT)
if nargin < 4 || isempty(options)
  options = struct();
end



%% Algorithm

% Put time from rows into columns
u     = transpose(u);
udot  = transpose(udot);
uddot = transpose(uddot);

% Position solutions
g0 = u([1,2,3,4, 5,6,7],:);
qe = u(8:end,:);

% Velocity solutions
eta0 = udot([1,2,3,4,5,6],:);
qedot = udot(7:end,:);

% Acceleration solutions
eta0dot = uddot([1,2,3,4,5,6],:);
qeddot = uddot(7:end,:);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
