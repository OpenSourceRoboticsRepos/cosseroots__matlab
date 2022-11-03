function [T, eta] = reconstruction(obj, varargin)%#codegen
%% RECONSTRUCTION
%
% Inputs:
% 
%   JOINT                   Joint object.
%
%   XQ                       Px1 array of joint positions.
%
%   S                       1xN array of coordinates at which to evaluate T and
%                           eta.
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

% RECONSTRUCTION(OBJ, XQ)
narginchk(2, 2);



%% Algorithm

setup(obj);

xq = validateInputForwardRNEA(obj, varargin{:});

% Go through the joint
[T, eta] = reconstructionImpl(obj, xq);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
