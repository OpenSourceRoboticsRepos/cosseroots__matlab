function x = reconstruction(zeta, eta)
%% RECONSTRUCTION
%
% X = RECONSTRUCTION()
%
% X = RECONSTRUCTION(ZETA)
%
% X = RECONSTRUCTION(ZETA, ETA)
%
% Inputs:
%
%   ZETA                    6xN array of 6x1 homogeneous variations over N
%                           samples.
%
%   ETA                     6xN array of 6x1 twists over N samples.
%
% Outputs:
%
%   X                       Structure with fields
%                             ZETA  6xN
%                             ETA   6xN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Initial release



%% Initialization

persistent indZeta indEta

if isempty(indZeta)
  indZeta = 0 + [1,2,3,4,5,6];
  indEta  = 6 + [1,2,3,4,5,6];
end



%% Parse arguments

% RECONSTRUCTION()
% RECONSTRUCTION(ZETA)
% RECONSTRUCTION(ZETA, ETA)
narginchk(0, 2);

% RECONSTRUCTION(___)
% X = RECONSTRUCTION(___)
nargoutchk(0, 1);

% RECONSTRUCTION()
if nargin < 1
  zeta = tformunit();
  eta  = [];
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
  
  if nx > 6
    eta_ = zeta(indEta,:);
  end
  
  x = cosseroots.state.variation.reconstruction(zeta_, eta_);
  
  return;
end

% RECONSTRUCTION(ZETA)
if nargin < 2 || isempty(eta)
  eta = twistunit(nz);
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.variation.reconstruction' ...
  , 'zeta'  , zeta ...
  , 'eta'   , eta ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
