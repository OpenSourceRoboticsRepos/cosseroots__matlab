function vFn = backward(vF, vFc)
%% BACKWARD Variation of backward kinematics of the RNEA to calculate child forces on parent joint
%
% VFN = BACKWARD(VF, VFC) calculates the new forces variation VFN on a joint
% given its current forces variation VF and the children's forces variation VFC.
% 
% Inputs:
%
%   VF                      6xV vector of forces variation of joint J.
%
%   VFC                     6xV vector of forces variation of child joint C.
%
% Outputs:
%
%   FN                      6xV vector of new forces variation acting on joint J.


%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Initial release



%% Parse arguments

% BACKWARD(VFP, VFJP)
narginchk(2, 2);

% BACKWARD(___)
% FPN = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm

vFn = vF + vFc;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
