function [jy0, jp0] = backward_j0(rod, t, g1, eta1, eta1dot, F1)
%% BACKWARD_J0 calculate initial values of sensitivity Jacobians for backward ODE
%
% [JY0, JP0] = BACKWARD_J0(ROD, T, G1, ETA1, ETA1DOT, F1) calculates the initial
% vaues of sensitivity Jacobians JY0 = dY(0)/dY0 and JP0 = dY(0)/dP for the
% backward ODE.
%
% Inputs:
%
%   ROD                     Rod object.
% 
%   T                       Scalar time.
% 
%   G1                      7x1 or 7x(19+3E) array of initial homogeneous
%                           transformations at distal end. If a 7x(19+3E) array,
%                           then G1(:,1) equals the homogeneous transformation
%                           and G1(:,2:end) equals the Jacobian dG1/dY0.
% 
%   ETA1                    6x1 or 6x(19+3E) array of initial twists at distal
%                           end. If a 7x(19+3E) array, then ETA1(:,1) equals the
%                           twist and ETA1(:,2:end) equals the Jacobian
%                           dETA1/dY0.
% 
%   ETA1DOT                 6x1 or 6x(19+3E) array of initial accelerations at
%                           distal end. If a 7x(19+3E) array, then ETA1DOT(:,1)
%                           equals the accelerationsand ETA1DOT(:,2:end) equals
%                           the Jacobian dETA1DOT/dY0.
% 
%   F1                      6x1 or 6x(19+3E) array of distal forces.
%
% Outputs:
%
%   JY0                     (25+E)x(25+E) array of initial values of Jacobian of
%                           solution with respect to Y0 (in this case
%                           Y0 = [G1, ETA1, ETA1DOT, F1]).
% 
%   JP0                     (25+E)x(3E) array of initial values of Jacobian of
%                           solution with respect to systems parameters i.e.,
%                           the elastic coordinates [ QE , QEDOT , QEDDOT ].



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Initial release



%% Parse arguments

narginchk(6, 6);

nargoutchk(2, 2);



%% Algorithm

% Quick variables
nqe = rod.NQe;

% Initial Jacobians given
if size(g1, 2) > 1
  g1_ = g1(:,1);
  g1(:,1) = [];
  eta1(:,1) = [];
  eta1dot(:,1) = [];
  jf1 = zeros(6, 19 + 3 * nqe);

  % Calculate initial value of Jacobian of F_LAMBDA
  % Derivative of rotation matrix WRT quaternions
  jr = quat2rotmjac(tform2quat(g1_));
  % Adjoint transformation of these rotation matrices
  gjr = cat(1, cat(2, jr, zeros(3, 1, 4)), cat(2, zeros(1, 3, 4), ones(1, 1, 4)));
  
  drqd = quat2rotmjac(tform2quat(g1_));
  dQdy0 = tform2quat(g1);
%   dR1dy0 = drqd .* permute(dQdy0, [3, 4, 1, 2]);
  
  for iy0 = 1:size(g1, 2)
    for iq = 1:4
      nr = 1;
      jr = drqd(:,:,iq) * dQdy0(iq,iy0);
      gjr = cat(1, cat(2, jr, zeros(3, 1, nr)), cat(2, zeros(1, 3, nr), ones(1, 1, nr)));
      gjr = blkdiag(jr, 1);
      jf1(:,iy0) = jf1(:,iy0) + transpose(adg(gjr)) * F1;
    end
  end
  
%   % Build initial Jacobian from sub-Jacobians
%   j0 = [ ...
%     g1(:,1:19)      , zeros(7, 6)   , zeros(7, nqe) , g1(:,20:end)        ; ...
%     eta1(:,1:19)    , zeros(6, 6)   , zeros(6, nqe) , eta1(:,20:end)      ; ...
%     eta1dot(:,1:19) , zeros(6, 6)   , zeros(6, nqe) , eta1dot(:,20:end)   ; ...
%     zeros(6, 19)    , eye(6, 6)     , zeros(6, nqe) , zeros(6, 3 * nqe)   ; ...
%     zeros(nqe, 19)  , zeros(nqe, 6) , eye(nqe, nqe) , zeros(nqe, 3 * nqe) ; ...
%   ];
  
  % Build initial Jacobian from sub-Jacobians
  j0 = [ ...
    g1(:,1:19)      , zeros(7, 6)                                   , zeros(7, nqe) , g1(:,20:end)        ; ...
    eta1(:,1:19)    , zeros(6, 6)                                   , zeros(6, nqe) , eta1(:,20:end)      ; ...
    eta1dot(:,1:19) , zeros(6, 6)                                   , zeros(6, nqe) , eta1dot(:,20:end)   ; ...
    jf1(:,1:19)     , transpose(adg(blkdiag(tform2rotm(g1_), 1)))   , zeros(6, nqe) , jf1(:,20:end)       ; ...
    zeros(nqe, 19)  , zeros(nqe, 6)                                 , eye(nqe, nqe) , zeros(nqe, 3 * nqe) ; ...
  ];

% No initial Jacobians given, so we will guess them
else
  j0 = [ eye(25 + nqe, 25 + nqe) , zeros(25 + nqe , 3 * nqe) ];

  % Calculate initial value of Jacobian of F_LAMBDA
  % Derivative of rotation matrix WRT quaternions
  jr = quat2rotmjac(tform2quat(g1));
  % Adjoint transformation of these rotation matrices
  gjr = cat(1, cat(2, jr, zeros(3, 1, 4)), cat(2, zeros(1, 3, 4), ones(1, 1, 4)));
  % And multiply each derivative with the distal force
  j0(19 + [1,2,3,4,5,6],[1,2,3,4]) = permute(pagemult(permute(adg(gjr), [2, 1, 3]), F1), [1, 3, 2]);
  % Derivative of Lambda with respect to only the distal force
  j0(19 + [1,2,3,4,5,6],19 + [1,2,3,4,5,6]) = transpose(adg(blkdiag(tform2rotm(g1), 1)));
  
end

% Split into Jacobian WRT initial state and wrt parameters
jy0 = j0(:,1:(25+nqe));
jp0 = j0(:,(25+nqe+1):end);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
