function k = makestate_k(g, eta, etadot)%#codegen
%% MAKESTATE_K
%
% K = MAKESTATE_K() creates a default kinematics state.
%
% K = MAKESTATE_K(G) creates a kinematics state from homogeneous
% transformation(s) G.
%
% K = MAKESTATE_K(G, ETA) also adds body twists ETA to the kinematics state(s).
%
% K = MAKESTATE_K(G, ETA, ETADOT) additionally adds body twist velocities ETADOT
% to the kinematic state(s).
%
% K = MAKESTATE_K([ G ; ETA ; ETADOT ], true) simply copies the input
% to the output as it is already the right format.
%
% Inputs:
%
%   G                       7xN array of body's homogeneous transformations.
% 
%   ETA                     6xN array of body twists.
% 
%   ETADOT                  6xN array of body twist velocities.
%
% Outputs:
%
%   K                       19xN array of kinematic states.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-07
% Changelog:
%   2022-09-07
%       * Initial release



%% Parse arguments

% MAKESTATE_K()
% MAKESTATE_K(G)
% MAKESTATE_K(G, ETA)
% MAKESTATE_K(G, ETA, ETADOT)
narginchk(0, 3);

% MAKESTATE_K(___)
% X = MAKESTATE_K(___)
nargoutchk(0, 1);

% MAKESTATE_K([ G ; ETA ; ETADOT ], [])
% MAKESTATE_K([ G ; ETA ; ETADOT ], TRUE)
if nargin == 2 && ( isempty(eta) || ( islogical(eta) && eta ) )
  k = g;
  
  return
  
end

% MAKESTATE_K()
if nargin < 1 || isempty(g)
  g = tparzeros();
end

% Ensure G is a column vector
if isvector(g)
  g = reshape(g, [], 1);
end

% Pad K to be a 19xN array around the homogeneous transformation
k = cat(1, g, zeros(19 - size(g, 1), size(g, 2)));

% MAKESTATE_K(G, ETA)
if nargin > 1 && ~isempty(eta)
  k(8:13,:) = eta;
end

% MAKESTATE_K(G, ETA, ETADOT)
if nargin > 2 && ~isempty(etadot)
  k(14:19,:) = etadot;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
