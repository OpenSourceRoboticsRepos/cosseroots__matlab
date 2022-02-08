function varargout = tidm(rod, g0, qe, eta0, qedot, eta0dot, qeddot, F1)%#codegen
%% TIDM Sovle the tangent inverse dynamics model of a rod
%
% [F0QA, JACF0QA] = TIDM(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
%
% [F0QA, JACF0QA] = TIDM(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
%
% [F0, QA, JACF0QA] = TIDM(___)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G0                  Description of argument G0
%
%   QE                  Description of argument QE
%
%   ETA0                Description of argument ETA0
%
%   QEDOT               Description of argument QEDOT
%
%   ETA0DOT             Description of argument ETA0DOT
%
%   QEDDOT              Description of argument QEDDOT
%
%   F1                  Description of argument F1
%
% Outputs:
%
%   F0QA                Description of argument F0QA
%
%   JACF0QA             Description of argument JACF0QA
%
%   F0                  Description of argument F0
%
%   QA                  Description of argument QA
%
% See also:
%   COSSEROOTS.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-08
% Changelog:
%   2022-02-08
%       * Initial release



%% Parse arguments

% TIDM(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% TIDM(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
narginchk(7, 8);

% TIDM(___)
% F0QA = TIDM(___)
% [F0QA, JACF0QA] = TIDM(___)
% [F0, QA, JACF0QA] = TIDM(___)
nargoutchk(1, 3);

% TIDM(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
if nargin < 8 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end



%% Algorithm

% Evaluate IDM with the correct callback depending on the rod's kinematics
% solver property
[F0Qa, JacF0Qa] = feval( ...
  str2func(['cosseroots.dynamics.' , rod.KinematicsSolver , '.tidm']) ...
  , rod ...
  , g0, qe ...
  , eta0, qedot ...
  , eta0dot, qeddot ...
  , F1 ...
);

% [F0, QA, JACF0QA] = TIDM(___)
if nargout > 2
  [F0, Qa] = unbundle(F0Qa, 6, -1);
  varargout = {F0, Qa, JacF0Qa};

% [F0QA, JACF0QA] = TIDM(___)
elseif nargout > 1
  varargout = {F0Qa, JacF0Qa};

% F0QA = TIDM(___)
else
  varargout = {F0Qa};
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
