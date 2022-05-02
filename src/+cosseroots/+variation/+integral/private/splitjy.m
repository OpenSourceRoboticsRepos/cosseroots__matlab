function [jy0, jp] = splitjy(jy, nqe)
%% SPLITJY Split full Jacobian matrix into Jacobian wrt Y0 and Jacobian wrt P
%
% [JY0, JP] = SPLITJY(JY)
%
% Inputs:
%
%   JY                      Description of argument JY
%
% Outputs:
%
%   JY0                     Description of argument JY0
% 
%   JP                      Description of argument JP



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-15
% Changelog:
%   2022-02-15
%       * Initial release



%% Parse arguments

% SPLITJY(JY)
narginchk(1, 1);

% [JY0, JP] = SPLITJY(___)
nargoutchk(2, 2);



%% Algorithm

nl = 19 + 3 * nqe;

% Indices of parameters
idxP = 19 + (1:nl);

% Jacobian WRT initial state(s)
jy0 = jy(:,[ 1:19 , (idxP+1):end ]);

% Jacobian WRT parameters (elastic coordinates)
jp = jy(:,idxP);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
