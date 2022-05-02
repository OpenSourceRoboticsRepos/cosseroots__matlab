function x = reconstruction(g, eta)
%% RECONSTRUCTION
%
% X = RECONSTRUCTION()
%
% X = RECONSTRUCTION(G)
%
% X = RECONSTRUCTION(G, ETA)
%
% Inputs:
%
%   G                       7xN array of 7x1 homogeneous transformations over N
%                           samples.
%
%   ETA                     6xN array of 6x1 twists over N samples.
%
% Outputs:
%
%   X                       Structure with fields
%                             G     7xN
%                             ETA   6xN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Initial release



%% Initialization

persistent indG indEta

if isempty(indG)
  indG   = 0 + [1,2,3,4,5,6,7];
  indEta = 7 + [1,2,3,4,5,6];
end



%% Parse arguments

% RECONSTRUCTION()
% RECONSTRUCTION(G)
% RECONSTRUCTION(G, ETA)
narginchk(0, 2);

% RECONSTRUCTION(___)
% X = RECONSTRUCTION(___)
nargoutchk(0, 1);

% RECONSTRUCTION()
if nargin < 1
  g   = tformunit();
  eta = [];
end

% Ensure G is a column vector
if isvector(g)
  g = g(:);
end

% Number of states
nx = size(g, 1);
% Number of samples
ng = size(g, 2);

% RECONSTRUCTION(Y)
if nargin == 1 && nx > 7
  g_      = g(indG,:);
  eta_    = [];
  
  if nx > 7
    eta_ = g(indEta,:);
  end
  
  x = cosseroots.state.reconstruction(g_, eta_);
  
  return
end

% RECONSTRUCTION(G)
if nargin < 2 || isempty(eta)
  eta = twistunit(ng);
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.reconstruction' ...
  , 'g'     , g ...
  , 'eta'   , eta ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
