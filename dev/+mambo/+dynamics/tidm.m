function [F0Qa, vF0Qa] = tidm(mdl, t, q, fext, vq, options)
%% TIDM Tangent of inverse dynamics model of the whole system
%
% [F0QA, VF0QA] = TIDM(MDL, T, Q, FEXT, VQ)
%
% [F0QA, VF0QA] = TIDM(MDL, T, Q, FEXT, VQ, OPTIONS)
%
% Inputs:
%
%   MDL                     Model object.
% 
%   T                       Scalar time at which to evaluate the IDM.
%
%   Q                       Joint state structure with fields
%                             q       Qx1
%                             qdot    Qx1
%                             qddot   Qx1
% 
%   FEXT                    6xB vector of distal forces in world frame on all
%                           bodies.
%
%   Q                       Joint state structure with fields
%                             q       QxV
%                             qdot    QxV
%                             qddot   QxV
%
%   OPTIONS                 Options structure to parametrize some lower-level
%                           algorithms.
%
% Outputs:
%
%   F0QA                    (6+Q)x1 vector F0QA = [ F0 ; QA ] of forces F0
%                           acting on the floating base and QA of net internal
%                           actuation forces on each joint.
%
%   VF0QA                   (6+Q)xV array VF0QA = [ VF0 ; VQA ] of variation of
%                           floating-base forces VF0 and of variation of joint
%                           actuation forces VQA.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-03
% Changelog:
%   2022-08-03
%       * Initial release



%% Parse arguments

% TIDM(MDL, T, Q, FEXT, VQ)
% TIDM(MDL, T, Q, FEXT, VQ, OPTIONS)
narginchk(5, 6);

% [F0QA, VF0QA] = TIDM(___)
nargoutchk(2, 2);

% TIDM(MDL, T, Q, FEXT, VQ)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Algorithm

% Forward projection
[x, j] = mambo.kinematics.forward(mdl, t, q, options);

% Backward projection
[F0Qa, F] = mambo.kinematics.backward(mdl, t, x, q, fext, options);

% Variation of forward projection
[vx, vj] = mambo.variation.forward(mdl, t, q, vq, options);

% Variation of backward projection
vF0Qa = mambo.variation.backward(mdl, t, x, q, fext, vx, vq, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
