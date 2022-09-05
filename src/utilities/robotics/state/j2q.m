function q = j2q(j)%#codegen
%% J2Q Extract joint positions from joint state vector
%
% Q = J2Q(J) extracts joint positions Q from joint state vector J.
%
% Inputs:
%
%   J                       MxN array of joint states.
%
% Outputs:
%
%   Q                       PxN array of joint position values.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% J2Q(J)
narginchk(1, 1);

% J2Q(___)
% Q = J2Q(___)
nargoutchk(0, 1);



%% Algorithm

% Calculate a third of states so we can infer number of position and
% velocity/acceleration states
m = size(j, 1) / 3;

% And hyper slice to preserve higher dimensions
q = hslice(j, 1, 1:floor(m));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
