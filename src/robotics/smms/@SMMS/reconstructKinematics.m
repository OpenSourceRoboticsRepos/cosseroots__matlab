function [T, eta, etadot] = reconstructKinematics(obj, varargin)
%% RECONSTRUCTKINEMATICS Reconstruct each body's kinematics
%
% RECONSTRUCTKINEMATICS(OBJ)
%
% RECONSTRUCTKINEMATICS(OBJ, Q)
%
% RECONSTRUCTKINEMATICS(OBJ, Q, QDOT)
%
% RECONSTRUCTKINEMATICS(OBJ, Q, QDOT, QDDOT)



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% RECONSTRUCTKINEMATICS(OBJ)
% RECONSTRUCTKINEMATICS(OBJ, Q)
% RECONSTRUCTKINEMATICS(OBJ, Q, QDOT)
% RECONSTRUCTKINEMATICS(OBJ, Q, QDOT, QDDOT)
narginchk(1, 4);

% RECONSTRUCTKINEMATICS(___)
% T = RECONSTRUCTKINEMATICS(___)
% [T, ETA] = RECONSTRUCTKINEMATICS(___)
% [T, ETA, ETADOT] = RECONSTRUCTKINEMATICS(___)
nargoutchk(0, 3);

% Validate inputs
[q, qdot, qddot] = validateDynamicsInputs(obj, varargin{1:3});



%% Algorithm

% Number of bodies
nb = obj.NumBody;
T  = tformzeros(nb);

% Then transform quantities from joint right-side frame to body frame
% [T, ETA, ETADOT] = RECONSTRUCTKINEMATICS(___)
if nargout > 2
  [T_, eta_, etadot_] = forwardRNEA(obj, q, qdot, qddot);

  % Calculate absolute transformations of each body
  for ib = 1:nb
    T(:,:,ib) = tformmul(T_(:,:,ib), obj.Joint{ib}.BodyToJointTransform);
  end
  % Transform twists
  eta    = transformTwist(eta_, T_, T);
  etadot = transformTwist(etadot_, T_, T);

% [T, ETA] = RECONSTRUCTKINEMATICS(___)
elseif nargout > 1
  [T_, eta_] = forwardRNEA(obj, q, qdot, qddot);

  % Calculate absolute transformations of each body
  for ib = 1:nb
    T(:,:,ib) = tformmul(T_(:,:,ib), obj.Joint{ib}.BodyToJointTransform);
  end
  % Transform twists
  eta = transformTwist(eta_, T_, T);

% T = RECONSTRUCTKINEMATICS(___)
% RECONSTRUCTKINEMATICS(___)
else
  T_ = forwardRNEA(obj, q, qdot, qddot);

  % Calculate absolute transformations of each body
  for ib = 1:nb
    T(:,:,ib) = tformmul(T_(:,:,ib), obj.Joint{ib}.BodyToJointTransform);
  end

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
