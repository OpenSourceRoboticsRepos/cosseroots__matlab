function e = makestate_e(f, qa)%#codegen
%% MAKESTATE_E
%
% E = MAKESTATE_E() creates a default effort state.
%
% E = MAKESTATE_E(F) creates a effort state for forces F.
%
% E = MAKESTATE_E(F, QA) also adds actuation forces QA to the effort state
% vector.
%
% E = MAKESTATE_E([ F ; QA ], true) simply copies the input to the output
% as it is already the right format.
%
% Inputs:
%
%   F                       6xN array of generic forces.
% 
%   QA                      MxN array actuation forces.
%
% Outputs:
%
%   E                       (6+M)xN array of efforts.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-07
% Changelog:
%   2022-09-07
%       * Initial release



%% Parse arguments

% MAKESTATE_E()
% MAKESTATE_E(F)
% MAKESTATE_E(F, QA)
narginchk(0, 2);

% MAKESTATE_E(___)
% E = MAKESTATE_E(___)
nargoutchk(0, 1);

% MAKESTATE_E([ F ; QA ], [])
% MAKESTATE_E([ F ; QA ], TRUE)
if nargin == 2 && ( isempty(qa) || ( islogical(qa) && qa ) )
  e = f;
  
  return
  
end

% MAKESTATE_E()
if nargin < 1 || isempty(f)
  f = zeros(6, 1);
end

% Ensure F is a column vector
if isvector(f)
  f = reshape(f, [], 1);
end

% Copy over forces into effort state
e = f;

% MAKESTATE_E(F, QA)
if nargin > 1
  e = cat(1, e, qa);
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
