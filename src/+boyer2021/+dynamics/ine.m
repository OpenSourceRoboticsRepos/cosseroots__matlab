function [FcQc, FvQv, M] = ine(rod, q, qdot, g0, eta0, F1)
%% INE 
%
% INE(ROD, Q, QDOT, G0, ETA0)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   Q                   Description of argument Q
%
%   QDOT                Description of argument QDOT
%
%   G0                  Description of argument G0
%
%   ETA0                Description of argument ETA0
%
% Outputs:
%
%   FCQC                Description of argument FCQC
%
%   FVQV                Description of argument FVQV
%
%   M                   Description of argument M



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-22
% Changelog:
%   2021-10-22
%       * Initial release



%% Parse arguments


% INE(ROD, Q, QDOT, G0, ETA0)
% INE(ROD, Q, QDOT, G0, ETA0, F1)
narginchk(5, 6);
if nargin < 6 || isempty(F1)
  F1 = zeros(6, 1);
end

% INE(___)
% [FCQC] = INE(___)
% [FCQC, FVQV] = INE(___)
% [FCQC, FVQV, M] = INE(___)
nargoutchk(0, 3);



%% Do your code magic here

% Number of generalized coordinates
n = rod.NQ;

% Vectors of zeros of size of generalized coordinates and reference frame twists
zero_q    = 0 .* q;
zero_eta  = 0 .* eta0;

% Constant terms
FcQc = boyer2021.idm( ...
    rod ...
  , q ...             # q
  , zero_q ...        # qdot
  , zero_q ...        # qddot
  , g0 ...            # g
  , zero_eta ...      # eta0
  , zero_eta ...      # eta0dot
  , F1 ...            # F1
);

% Velocity-dependent terms
if nargout > 1
  FvQv = boyer2021.idm( ...
      rod ...
    , q ...             # q
    , qdot ...          # qdot
    , zero_q ...        # qddot
    , g0 ...            # g
    , eta0 ...          # eta0
    , zero_eta ...      # eta0dot
    , F1 ...            # F1
  ) - FcQc;
  
end

% Columns of mass matrix of reference frame
if nargout > 2
  MoMeo = zeros(6 + n, 6);
  Di = eye(6, 6);
  for di = 1:6
    MoMeo(:,di) = boyer2021.idm( ...
        rod ...
      , q ...             # q
      , zero_q ...        # qdot
      , zero_q ...        # qddot
      , g0 ...            # g
      , zero_eta ...      # eta0
      , Di(:,di) ...      # eta0dot
      , F1 ...            # F1
    ) - FcQc;

  end

  % Columns of mass matrix of generalized strain coordinates
  M0eMee = zeros(6 + n, n);
  Da = eye(n, n);
  for da = 1:n
    M0eMee(:,da) = boyer2021.idm( ...
        rod ...
      , q ...             # q
      , zero_q ...        # qdot
      , Da(:,da) ...      # qddot
      , g0 ...            # g
      , zero_eta ...      # eta0
      , zero_eta ...      # eta0dot
      , F1 ...            # F1
    ) - FcQc;

  end

  % Stack sub-mass matrices along rows
  M = [ MoMeo , M0eMee ];

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
