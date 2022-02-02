function dxds = odewrapper(fun, rod, s, x, p)
%% ODEWRAPPER Wraps an ODE function call
%
% ODEWRAPPER(FUN, ROD, S, X, P) wraps the function call to ODE-function FUN and
% turns the state vector X and parameter vector P into proper entries of the rod
% state at the respective path coordinate S. Internally, X is converted to Q, R,
% ETA, ETADOT, and possibly L and QA. Vector P is converted to M, QE, QEDOT, and
% QEDDOT.
%
% Inputs:
%
%   FUN                     Description of argument FUN
% 
%   ROD                     Description of argument ROD
% 
%   S                       Description of argument S
% 
%   X                       Description of argument X
% 
%   P                       Description of argument P
%
% Outputs:
%
%   DXDS                    Description of argument DXDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-02
% Changelog:
%   2022-02-02
%       * Initial release



%% Parse arguments

% ODEWRAPPER(FUN, ROD, S, X, P)
narginchk(5, 5);

% ODEWRAPPER(___)
% DXDS = ODEWRAPPER(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Unpack state vector into separate variables
[Qs, rs, etas, etasdot, LsQas] = unbundle(x, 4, 3, 6, 6, -1);

% Split ODE parameters into separate variables
[~, qe, qedot, qeddot] = unbundle(p, [6, 6], nqe, nqe, nqe);

% Calculate strains from generalized coordinates at current path coordinate
[xis, xisdot, xisddot] = cosseroots.kinematics.strains(rod, s, qe, qedot, qeddot);

% Build vector of arguments depending on size of arguments
args = {rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot};
% Append Ls and Qa if given
if ~isempty(LsQas)
  args = [args, LsQas(1:6), LsQas(7:end)];
end

% Dispatch
dxds = feval(fun, args{:});


end


% function v = makevarargin(varargin)
% %% MAKEVARARGIN
% 
% 
% v = varargin;
% v = v(~cellfun(@isempty, v));
% 
% end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
