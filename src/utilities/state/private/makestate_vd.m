function vd = makestate_vd(ve, vedot, veddot)%#codegen
%% MAKESTATE_VD
%
% VD = MAKESTATE_VD() creates a default deformation variation state.
%
% VD = MAKESTATE_VD(VE) creates a deformation state from deformation position
% variations VE.
%
% VD = MAKESTATE_VD(VE, VEDOT) also adds deformation velocities EDOT to the
% deformation state(s).
%
% VD = MAKESTATE_VD(VE, VEDOT, VEDDOT) also adds deformation accelerations EDDOT
% to the deformation state(s).
%
% VD = MAKESTATE_VD([ VE ; VEDOT ; VEDDOT ], true) simply copies the input to
% the output as it is already the right format.
%
% Inputs:
%
%   E                       6xVxN array of variation of deformation positions.
% 
%   VEDOT                   6xVxN array of variation of deformation velocitites.
% 
%   VEDDOT                  6xVxN array of variation of deformation accelerations.
%
% Outputs:
%
%   D                       18xVxN array of deformation variation states.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-07
% Changelog:
%   2022-09-07
%       * Initial release



%% Parse arguments

% MAKESTATE_VD()
% MAKESTATE_VD(VE)
% MAKESTATE_VD(VE, VEDOT)
% MAKESTATE_VD(VE, VEDOT, VEDDOT)
narginchk(0, 3);

% MAKESTATE_VD(___)
% D = MAKESTATE_VD(___)
nargoutchk(0, 1);

% MAKESTATE_VD([ VE ; VEDOT ; VEDDOT ], [])
% MAKESTATE_VD([ VE ; VEDOT ; VEDDOT ], TRUE)
if nargin == 2 && ( isempty(vedot) || ( islogical(vedot) && vedot ) )
  vd = ve;
  
  return
  
end

% MAKESTATE_VD()
if nargin < 1 || isempty(ve)
  ve = zeros(6, 1);
end

% Ensure VE is a column vector
if isvector(ve)
  ve = reshape(ve, [], 1);
end

% Pad VD to be a 18xN array
vd = cat(1, ve, zeros([ 18 - size(ve, 1) , size(ve, [ 2 , 3 ]) ]));

% MAKESTATE_VD(VE, VEDOT)
if nargin > 1
  vd(7:12,:,:) = vedot;
end

% MAKESTATE_VD(VE, VEDOT, VEDDOT)
if nargin > 2
  vd(13:18,:,:) = veddot;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
