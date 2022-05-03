function x = forward(zeta, eta, etadot)
%% FORWARD
%
% X = FORWARD()
%
% X = FORWARD(ZETA)
%
% X = FORWARD(ZETA, ETA)
%
% X = FORWARD(ZETA, ETA, ETADOT)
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
% Outputs:
%
%   X                       Structure with fields
%                             ZETA    6xN
%                             ETA     6xN
%                             ETADOT  6xN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Initial release



%% Initialization

persistent indZeta indEta indEtadot

if isempty(indZeta)
  indZeta   =  0 + [1,2,3,4,5,6];
  indEta    =  6 + [1,2,3,4,5,6];
  indEtadot = 12 + [1,2,3,4,5,6];
end



%% Parse arguments

% FORWARD()
% FORWARD(ZETA)
% FORWARD(ZETA, ETA)
% FORWARD(ZETA, ETA, ETADOT)
narginchk(0, 3);

% FORWARD(___)
% X = FORWARD(___)
nargoutchk(0, 1);

% FORWARD()
if nargin < 1
  zeta   = tformunit();
  eta    = [];
  etadot = [];
end

% Ensure ZETA is a column vector
if isvector(zeta)
  zeta = zeta(:);
end

% Number of states
nx = size(zeta, 1);
% Number of samples
nz = size(zeta, 2);

% FORWARD(Y)
if nargin == 1 && nx > 6
  zeta_   = zeta(indZeta,:);
  eta_    = [];
  etadot_ = [];
  
  if nx > 12
    etadot_ = zeta(indEtadot,:);
  end
    
  if nx > 6
    eta_ = zeta(indEta,:);
  end
  
  x = cosseroots.state.variation.forward(zeta_, eta_, etadot_);
  
  return;
end

% FORWARD(ZETA)
if nargin < 2 || isempty(eta)
  eta = twistunit(nz);
end

% FORWARD(ZETA, ETA)
if nargin < 3 || isempty(etadot)
  etadot = twistunit(nz);
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.variation.forward' ...
  , 'zeta'  , zeta ...
  , 'eta'   , eta ...
  , 'etadot', etadot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
