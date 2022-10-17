function Fn = backward(F, Fc)
%% BACKWARD Backward kinematics of the RNEA to calculate child forces on parent joint
%
% FN = BACKWARD(F, FC) calculates the new forces FN on a joint given its current
% forces F and the children's joint forces FC.
% 
% Inputs:
%
%   F                       6x1 vector of forces of joint J.
%
%   FC                      6x1 vector of forces of child joint C.
%
% Outputs:
%
%   FN                      6x1 vector of new forces acting on joint J.


%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Initial release



%% Parse arguments

% BACKWARD(FP, FJP)
narginchk(2, 2);

% BACKWARD(___)
% FPN = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm

Fn = F + Fc;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
