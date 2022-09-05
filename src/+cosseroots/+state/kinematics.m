function x = kinematics(varargin)
%% KINEMATICS
%
% X = KINEMATICS()
%
% X = KINEMATICS(G)
%
% X = KINEMATICS(G, ETA)
%
% X = KINEMATICS(G, ETA, ETADOT)
%
% Inputs:
%
%   G                       7xN array of 7x1 homogeneous transformations over N
%                           samples.
%
%   ETA                     6xN array of 6x1 twists over N samples.
%
%   ETADOT                  6xN array of 6x1 accelerations over N samples.
%
% Outputs:
%
%   X                       Structure with fields
%                             G       7xN
%                             ETA     6xN
%                             ETADOT  6xN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-09
% Changelog:
%   20220-08-09
%       * Replace `TWISTUNIT` with `TWISTZERO`
%   2022-07-20
%       * Speed and robustness improvements
%   2022-05-02
%       * Initial release

x = robotics.state.kinematics(varargin{:});

return



%% Initialization

persistent indG indEta indEtadot

if isempty(indG)
  indG      = 0  + [1,2,3,4,5,6,7];
  indEta    = 7  + [1,2,3,4,5,6];
  indEtadot = 13 + [1,2,3,4,5,6];
end



%% Parse arguments

% KINEMATICS()
% KINEMATICS(G)
% KINEMATICS(G, ETA)
% KINEMATICS(G, ETA, ETADOT)
narginchk(0, 3);

% KINEMATICS(___)
% X = KINEMATICS(___)
nargoutchk(0, 1);

% KINEMATICS()
if nargin < 1 || isempty(g)
  g = tformunit();
end

% Ensure G is a column vector
if isvector(g)
  g = g(:);
end

% Number of states
nr = size(g, 1);
% Number of samples
nc = size(g, 2);

% KINEMATICS(G)
if nargin < 2 || isempty(eta)
  eta = twistzero(nc);
end

% KINEMATICS(G, ETA)
if nargin < 3 || isempty(etadot)
  etadot = twistzero(nc);
end

% KINEMATICS(Y)
if nargin == 1
  % KINEMATICS(Y = [ G ; ETA ])
  if nr > 7
    eta = g(indEta,:);
  end
  
  % KINEMATICS(Y = [ G ; ETA ; ETADOT ])
  if nr > 13
    etadot = g(indEtadot,:);
  end
  
  % KINEMATICS(Y = G)
  % KINEMATICS(Y = [ G ; ETA ])
  % KINEMATICS(Y = [ G ; ETA ; ETADOT ])
  g = g(indG,:);
  
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.kinematics' ...
  , 'g'     , g ...
  , 'eta'   , eta ...
  , 'etadot', etadot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
