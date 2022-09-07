function d = makestate_d(e, edot, eddot)%#codegen
%% MAKESTATE_D
%
% D = MAKESTATE_D() creates a default deformation state.
%
% D = MAKESTATE_D(E) creates a deformation state from deformation
% positions E.
%
% D = MAKESTATE_D(E, EDOT) also adds deformation velocities EDOT to
% the deformation state(s).
%
% D = MAKESTATE_D(E, EDOT, EDDOT) also adds deformation accelerations
% EDDOT to the deformation state(s).
%
% D = MAKESTATE_D([ E ; EDOT ; EDDOT ], true) simply copies the input
% to the output as it is already the right format.
%
% Inputs:
%
%   E                       6xN array of deformation positions.
% 
%   EDOT                    6xN array of deformation velocities.
% 
%   EDDOT                   6xN array of deformation accelerations.
%
% Outputs:
%
%   D                       18xN array of deformation states.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-07
% Changelog:
%   2022-09-07
%       * Initial release



%% Parse arguments

% MAKESTATE_D()
% MAKESTATE_D(E)
% MAKESTATE_D(E, EDOT)
% MAKESTATE_D(E, EDOT, EDDOT)
narginchk(0, 3);

% MAKESTATE_D(___)
% D = MAKESTATE_D(___)
nargoutchk(0, 1);

% MAKESTATE_D([ E ; EDOT ; EDDOT ], [])
% MAKESTATE_D([ E ; EDOT ; EDDOT ], TRUE)
if nargin == 2 && ( isempty(edot) || ( islogical(edot) && edot ) )
  d = e;
  
  return
  
end

% MAKESTATE_D()
if nargin < 1 || isempty(e)
  e = zeros(6, 1);
end

% Ensure E is a column vector
if isvector(e)
  e = reshape(e, [], 1);
end

% Pad D to be a 18xN array
d = cat(1, e, zeros(18 - size(e, 1), size(e, 2)));

% MAKESTATE_D(E, EDOT)
if nargin > 1
  d(7:12,:) = edot;
end

% MAKESTATE_D(E, EDOT, EDDOT)
if nargin > 2
  d(13:18,:) = eddot;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
