function [T, eta] = reconstruction(obj, s, varargin)%#codegen
%% RECONSTRUCTION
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

% RECONSTRUCTION(OBJ, S, XQ)
narginchk(3, 3);



%% Algorithm

prepareObjectForUse(obj);

xq = validateInputForwardRNEA(obj, varargin{:});

% Go through joint
[T, eta] = reconstructionImpl(obj, s, xq);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
