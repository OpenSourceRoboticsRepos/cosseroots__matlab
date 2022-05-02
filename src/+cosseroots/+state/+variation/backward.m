function x = backward(zeta, eta, etadot, lambda, qa)
%% BACKWARD
%
% X = BACKWARD()
%
% X = BACKWARD(ZETA)
%
% X = BACKWARD(ZETA, ETA)
%
% X = BACKWARD(ZETA, ETA, ETADOT)
%
% X = BACKWARD(ZETA, ETA, ETADOT, LAMBDA)
%
% X = BACKWARD(ZETA, ETA, ETADOT, LAMBDA, QA)
%
% Inputs:
%
%   ZETA                    6xN array of 6x1 homogeneous variations over N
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
%                             ZETA    6xN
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

persistent indZeta indEta indEtadot indLambda indQa

if isempty(indZeta)
  indZeta   =  0 + [1,2,3,4,5,6];
  indEta    =  6 + [1,2,3,4,5,6];
  indEtadot = 12 + [1,2,3,4,5,6];
  indLambda = 18 + [1,2,3,4,5,6];
  indQa     = 25;
end



%% Parse arguments

% BACKWARD()
% BACKWARD(ZETA)
% BACKWARD(ZETA, ETA)
% BACKWARD(ZETA, ETA, ETADOT)
% BACKWARD(ZETA, ETA, ETADOT, LAMBDA)
% BACKWARD(ZETA, ETA, ETADOT, LAMBDA, QA)
narginchk(0, 5);

% BACKWARD(___)
% X = BACKWARD(___)
nargoutchk(0, 1);

% BACKWARD()
if nargin < 1
  zeta   = zeros(6, 1);
  eta    = [];
  etadot = [];
  lambda = [];
  qa     = [];
end

% Ensure ZETA is a column vector
if isvector(zeta)
  zeta = zeta(:);
end

% Number of states
nx = size(zeta, 1);
% Number of samples
nz = size(zeta, 2);

% RECONSTRUCTION(Y)
if nargin == 1 && nx > 6
  zeta_   = zeta(indZeta,:);
  eta_    = [];
  etadot_ = [];
  lambda_ = [];
  qa_     = [];
  
  if nx > 24
    qa_ = zeta(indQa,:);
  end
    
  if nx > 18
    lambda_ = zeta(indLambda,:);
  end
    
  if nx > 12
    etadot_ = zeta(indEtadot,:);
  end
    
  if nx > 6
    eta_ = zeta(indEta,:);
  end
  
  x = cosseroots.state.variation.backward(zeta_, eta_, etadot_, lambda_, qa_);
  
  return;
  return;
end

% BACKWARD(ZETA)
if nargin < 2 || isempty(eta)
  eta = twistunit(nz);
end

% BACKWARD(ZETA, ETA)
if nargin < 3 || isempty(etadot)
  etadot = twistunit(nz);
end

% BACKWARD(ZETA, ETA, ETADOT)
if nargin < 4 || isempty(lambda)
  lambda = zeros(6, nz);
end

% BACKWARD(ZETA, ETA, ETADOT, LAMBDA)
if nargin < 5 || isempty(qa)
  qa = zeros(0, nz);
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.variation.backward' ...
  , 'zeta'  , zeta ...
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
