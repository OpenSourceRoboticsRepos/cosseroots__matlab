function q = vj2q(vj)%#codegen
%% J2Q Extract variation of joint positions from variation of joint state vector
%
% Q = VJ2Q(VJ) extracts variation of joint positions Q from variation of joint
% state vector VJ.
%
% Inputs:
%
%   VJ                      MxVxN array of variations of joint states.
%
% Outputs:
%
%   Q                       PxVxN array of joint position values.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% VJ2Q(VJ)
narginchk(1, 1);

% VJ2Q(___)
% Q = VJ2Q(___)
nargoutchk(0, 1);



%% Algorithm

% Calculate a third of states so we can infer number of position and
% velocity/acceleration states
m = size(vj, 1) / 3;

% And hyper slice to preserve higher dimensions
q = hslice(vj, 1, 1:floor(m));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
