function [vzeta, veta] = tangentReconstruction(obj, s, varargin)%#codegen
%% TANGENTRECONSTRUCTION
%
% Inputs:
% 
%   JOINT                   Joint object.
%
%   S                       1xN array of coordinates at which to evaluate T and
%                           eta.
%
%   XQ                      Px1 array of joint positions.
%
%   VXQ                     Px1 array of joint positions.
%
% Outputs:
%
%   T                       4x4xN array of joint transmitted homogeneous
%                           transformation matrices.
% 
%   ETA                     6xN array of joint transmitted twists.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%     * Initial release
    


%% Parse Arguments

% TANGENTRECONSTRUCTION(OBJ, S, XQ, VXQ)
narginchk(3, 4);



%% Algorithm

prepareObjectForUse(obj);

[xq, vxq] = validateInputForwardRNEA(obj, varargin{:});

% Go through joint
[vzeta, veta] = tangentReconstructionImpl(obj, s, xq, vxq);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
