function v = twist2lin(eta)%#codegen
%% TWIST2LIN Convert a twist to linear velocities
%
% V = TWIST2LIN(ETA) converts twist ETA to linear velocities V.
%
% Inputs:
%
%   ETA                     6xN array of twists.
%
% Outputs:
%
%   V                       3xN array of linear velocities.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-05
% Changelog:
%   2022-08-05
%       * Use `HSLICE` in order to preserve array dimensionality
%       * Comment code
%   2022-04-25
%       * Initial release



%% Parse arguments

% TWIST2LIN(ETA)
narginchk(1, 1);

% V = TWIST2LIN(___)
nargoutchk(0, 1);



%% Algorithm

% Persistently store indices
persistent ind

% Populate indices
if isempty(ind)
  ind = [ 4 , 5 , 6 ];
end

% Extract
v = hslice(eta, 1, ind);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
