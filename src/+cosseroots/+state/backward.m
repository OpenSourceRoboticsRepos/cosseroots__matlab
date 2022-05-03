function x = backward(g, eta, etadot, lambda, qa)
%% BACKWARD
%
% X = BACKWARD()
%
% X = BACKWARD(G)
%
% X = BACKWARD(G, ETA)
%
% X = BACKWARD(G, ETA, ETADOT)
%
% X = BACKWARD(G, ETA, ETADOT, LAMBDA)
%
% X = BACKWARD(G, ETA, ETADOT, LAMBDA, QA)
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
%   LAMBDA                  6xN array of 6x1 internal stresses over N samples.
%
%   QA                      ExN array of Ex1 generalized strains over N samples.
%
% Outputs:
%
%   X                       Structure with fields
%                             G       7xN
%                             ETA     6xN
%                             ETADOT  6xN
%                             LAMBDA  6xN
%                             QA      0xN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Initial release



%% Initialization

persistent indG indEta indEtadot indLambda indQa

if isempty(indG)
  indG       = 0 + [1,2,3,4,5,6,7];
  indEta     = 7 + [1,2,3,4,5,6];
  indEtadot = 13 + [1,2,3,4,5,6];
  indLambda = 19 + [1,2,3,4,5,6];
  indQa     = 26;
end



%% Parse arguments

% BACKWARD()
% BACKWARD(G)
% BACKWARD(G, ETA)
% BACKWARD(G, ETA, ETADOT)
% BACKWARD(G, ETA, ETADOT, LAMBDA)
% BACKWARD(G, ETA, ETADOT, LAMBDA, QA)
narginchk(0, 5);

% BACKWARD(___)
% X = BACKWARD(___)
nargoutchk(0, 1);

% BACKWARD()
if nargin < 1
  g = tformunit();
  eta    = [];
  etadot = [];
  lambda = [];
  qa     = [];
end

% Ensure G is a column vector
if isvector(g)
  g = g(:);
end

% Number of states
nx = size(g, 1);
% Number of samples
ng = size(g, 2);

% BACKWARD(Y)
if nargin == 1 && nx > 7
  g_      = g(indG,:);
  eta_    = [];
  etadot_ = [];
  lambda_ = [];
  qa_     = [];
  
  if nx > 25
    qa_ = g(indQa,:);
  end
    
  if nx > 19
    lambda_ = g(indLambda,:);
  end
    
  if nx > 13
    etadot_ = g(indEtadot,:);
  end
    
  if nx > 7
    eta_ = g(indEta,:);
  end
  
  x = cosseroots.state.backward(g_, eta_, etadot_, lambda_, qa_);
  
  return;
end

% BACKWARD(G)
if nargin < 2 || isempty(eta)
  eta = twistunit(ng);
end

% BACKWARD(G, ETA)
if nargin < 3 || isempty(etadot)
  etadot = twistunit(ng);
end

% BACKWARD(G, ETA, ETADOT)
if nargin < 4 || isempty(lambda)
  lambda = zeros(6, ng);
end

% BACKWARD(G, ETA, ETADOT, LAMBDA)
if nargin < 5 || isempty(qa)
  qa = zeros(0, ng);
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.backward' ...
  , 'g'     , g ...
  , 'eta'   , eta ...
  , 'etadot', etadot ...
  , 'lambda', lambda ...
  , 'qa'    , qa ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
