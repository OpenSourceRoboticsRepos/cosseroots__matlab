function x = kinematics(g, eta, etadot)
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
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Initial release



%% Initialization

persistent indG indEta indEtadot

if isempty(indG)
  indG       = 0 + [1,2,3,4,5,6,7];
  indEta     = 7 + [1,2,3,4,5,6];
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
if nargin < 1
  g      = tformunit();
  eta    = [];
  etadot = [];
end

% Ensure G is a column vector
if isvector(g)
  g = g(:);
end

% Number of states
nx = size(g, 1);
% Number of samples
ng = size(g, 2);

% KINEMATICS(Y)
if nargin == 1 && nx > 7
  g_      = g(indG,:);
  eta_    = [];
  etadot_ = [];
    
  if nx > 13
    etadot_ = g(indEtadot,:);
  end
    
  if nx > 7
    eta_ = g(indEta,:);
  end
  
  x = cosseroots.state.kinematics(g_, eta_, etadot_);
  
  return;
end

% KINEMATICS(G)
if nargin < 2 || isempty(eta)
  eta = twistunit(ng);
end

% KINEMATICS(G, ETA)
if nargin < 3 || isempty(etadot)
  etadot = twistunit(ng);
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
