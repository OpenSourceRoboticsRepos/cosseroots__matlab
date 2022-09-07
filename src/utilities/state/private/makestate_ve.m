function ve = makestate_ve(vf, vqa)%#codegen
%% MAKESTATE_VE
%
% VE = MAKESTATE_VE() creates a default effort varation state.
%
% VE = MAKESTATE_VE(VF) creates a effort variaton state for forces variation VF.
%
% VE = MAKESTATE_VE(VF, VQA) also adds actuation forces variation VQA to the
% effort variation state vector.
%
% VE = MAKESTATE_VE([ VF ; VQA ], true) simply copies the input to the output
% as it is already the right format.
%
% Inputs:
%
%   VF                      6xVxN array of generic force variations.
% 
%   VQA                     MxVxN array actuation force variation.
%
% Outputs:
%
%   VE                      (6+M)xVxN array of effort variations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-07
% Changelog:
%   2022-09-07
%       * Initial release



%% Parse arguments

% MAKESTATE_VE()
% MAKESTATE_VE(VF)
% MAKESTATE_VE(VF, VQA)
narginchk(0, 2);

% MAKESTATE_VE(___)
% E = MAKESTATE_VE(___)
nargoutchk(0, 1);

% MAKESTATE_VE([ VF ; VQA ], [])
% MAKESTATE_VE([ VF ; VQA ], TRUE)
if nargin == 2 && ( isempty(vqa) || ( islogical(vqa) && vqa ) )
  ve = vf;
  
  return
  
end

% MAKESTATE_VE()
if nargin < 1 || isempty(vf)
  vf = zeros(6, 1);
end

% Ensure F is a column vector
if isvector(vf)
  vf = reshape(vf, [], 1);
end

% Copy over forces into effort state
ve = vf;

% MAKESTATE_VE(F, QA)
if nargin > 1
  ve = cat(1, ve, vqa);
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
