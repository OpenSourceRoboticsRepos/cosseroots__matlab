function q = tform2quat(g)%#codegen
%% TFORM2QUAT
%
% Q = TFORM2QUAT(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations.
%
% Outputs:
%
%   Q                       4xN array of quaternions.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-05
% Changelog:
%   2022-08-05
%       * Use `HSLICE` in order to preserve array dimensionality
%   2022-03-11
%       * Initial release



%% Parse arguments

% TFORM2QUAT(G)
narginchk(1, 1);

% TFORM2QUAT(___)
% Q = TFORM2QUAT(___)
nargoutchk(0, 1);



%% Algorithm

% Persistently store indices
persistent ind

% Populate indices
if isempty(ind)
  ind = [ 1 , 2 , 3 , 4 ];
end

% Just extract quaternions
q = hslice(g, 1, ind);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
