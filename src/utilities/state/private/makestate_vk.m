function vk = makestate_vk(vzeta, veta, vetadot)%#codegen
%% MAKESTATE_VK
%
% VK = MAKESTATE_VK() creates a default kinematics variation state.
%
% VK = MAKESTATE_VK(VZETA) creates a kinematics variation state from homogeneous
% transformation variation ZETA.
%
% VK = MAKESTATE_VK(ZETA, VETA) also adds body twists ETA to the kinematic
% state(s).
%
% VK = MAKESTATE_VK(ZETA, VETA, VETADOT) additionally adds body twist
% velocities ETADOT to the kinematic state(s).
%
% VK = MAKESTATE_VK([ ZETA ; VETA ; VETADOT ], true) simply copies the input
% to the output as it is already the right format.
%
% Inputs:
%
%   ZETA                    6xVxN array of body's homogeneous transformation
%                           variations.
% 
%   VETA                    6xVxN array of body twists variations.
% 
%   VETADOT                 6xVxN array of body twist velocity variations.
%
% Outputs:
%
%   K                       18xVxN array of kinematics variations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-07
% Changelog:
%   2022-09-07
%       * Initial release



%% Parse arguments

% MAKESTATE_VK()
% MAKESTATE_VK(ZETA)
% MAKESTATE_VK(ZETA, VETA)
% MAKESTATE_VK(ZETA, VETA, VETADOT)
narginchk(0, 3);

% MAKESTATE_VK(___)
% X = MAKESTATE_VK(___)
nargoutchk(0, 1);

% MAKESTATE_VK([ ZETA ; VETA ; VETADOT ], [])
% MAKESTATE_VK([ ZETA ; VETA ; VETADOT ], TRUE)
if nargin == 2 && ( isempty(veta) || ( islogical(veta) && veta ) )
  vk = vzeta;
  
  return
  
end

% MAKESTATE_VK()
if nargin < 1 || isempty(vzeta)
  vzeta = zeros(6, 1);
end

% Ensure ZETA is a column vector
if isvector(vzeta)
  vzeta = reshape(vzeta, [], 1);
end

% Pad VK to be an 18xN array around the homogeneous transformation
vk = cat(1, vzeta, zeros([ 18 - size(vzeta, 1) , size(vzeta, [ 2 , 3 ]) ]));

% MAKESTATE_VK(ZETA, VETA)
if nargin > 1 && ~isempty(veta)
  vk(7:12,:,:) = veta;
end

% MAKESTATE_VK(ZETA, VETA, VETADOT)
if nargin > 2 && ~isempty(vetadot)
  vk(13:18,:,:) = vetadot;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
