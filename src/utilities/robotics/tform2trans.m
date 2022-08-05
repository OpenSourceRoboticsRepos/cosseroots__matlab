function p = tform2trans(g)%#codegen
%% TFORM2TRANS
%
% P = TFORM2TRANS(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations.
%
% Outputs:
%
%   P                       3xN array of translation vectors.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-05
% Changelog:
%   2022-08-05
%       * Use `HSLICE` in order to preserve array dimensionality
%   2022-03-11
%       * Initial release



%% Parse arguments

% TFORM2TRANS(G)
narginchk(1, 1);

% TFORM2TRANS(___)
% P = TFORM2TRANS(___)
nargoutchk(0, 1);



%% Algorithm

% Persistently store indices
persistent ind

% Populate indices
if isempty(ind)
  ind = [ 5 , 6 , 7 ];
end

% Extract
p = hslice(g, 1, ind);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
