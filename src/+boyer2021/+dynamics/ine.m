function [FcQc, FvQv, M] = ine(rod, g0, q, eta0, qdot, F1)
%% INE 
%
% INE(ROD, G0, Q, ETA0, QDOT)
%
% INE(ROD, G0, Q, ETA0, QDOT, F1)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G0                  Description of argument G0
%
%   Q                   Description of argument Q
%
%   ETA0                Description of argument ETA0
%
%   QDOT                Description of argument QDOT
%
%   F1                  Description of argument F1
%
% Outputs:
%
%   FCQC                Description of argument FCQC
%
%   FVQV                Description of argument FVQV
%
%   M                   Description of argument M
%
% See also:
%   BOYER2021.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-14
% Changelog:
%   2021-12-14
%       * Respect new location of IDM algorithm
%       * Add section "See also" in H1
%       * Update internal variable names for mass matrix columns to be the same
%       * Use pre-calculated for-loop arguments in mass matrix for-loops
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-10-22
%       * Initial release
% Todo:
%   * Find correct name for this function as it is not the Inverse Newton-Euler
%   algorithm



%% Parse arguments


% INE(ROD, G0, Q, ETA0, QDOT)
% INE(ROD, G0, Q, ETA0, QDOT, F1)
narginchk(5, 6);
if nargin < 6 || isempty(F1)
  F1 = zeros(6, 1);
end

% INE(___)
% [FCQC] = INE(___)
% [FCQC, FVQV] = INE(___)
% [FCQC, FVQV, M] = INE(___)
nargoutchk(0, 3);



%% Algorithm

% Number of generalized coordinates
n = rod.NQ;

% Vectors of zeros of size of generalized coordinates and reference frame twists
zero_q    = 0 .* q;
zero_eta  = 0 .* eta0;

% Constant terms
FcQc = boyer2021.dynamics.idm( ...
    rod ...
  , g0 ...            # g
  , q ...             # q
  , zero_eta ...      # eta0
  , zero_q ...        # qdot
  , zero_eta ...      # eta0dot
  , zero_q ...        # qddot
  , F1 ...            # F1
);

% Velocity-dependent terms
if nargout > 1
  FvQv = boyer2021.dynamics.idm( ...
      rod ...
    , g0 ...            # g
    , q ...             # q
    , eta0 ...          # eta0
    , qdot ...          # qdot
    , zero_eta ...      # eta0dot
    , zero_q ...        # qddot
    , F1 ...            # F1
  ) - FcQc;
  
end

% Columns of mass matrix of reference frame
if nargout > 2
  M0Me0 = zeros(6 + n, 6);
  Di = eye(6, 6);
  
  for di = [1,2,3,4,5,6]
    M0Me0(:,di) = boyer2021.dynamics.idm( ...
        rod ...
      , g0 ...            # g0
      , q ...             # q
      , zero_eta ...      # eta0
      , zero_q ...        # qdot
      , Di(:,di) ...      # eta0dot
      , zero_q ...        # qddot
      , F1 ...            # F1
    ) - FcQc;

  end

  % Columns of mass matrix of generalized strain coordinates
  M0eMee = zeros(6 + n, n);
  Da = eye(n, n);
  dax = 1:n;
  for da = dax
    M0eMee(:,da) = boyer2021.dynamics.idm( ...
        rod ...
      , g0 ...            # g0
      , q ...             # q
      , zero_eta ...      # eta0
      , zero_q ...        # qdot
      , zero_eta ...      # eta0dot
      , Da(:,da) ...      # qddot
      , F1 ...            # F1
    ) - FcQc;

  end

  % Stack sub-mass matrices along rows
  M = [ M0Me0 , M0eMee ];

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
