function reset(obj)
%% RESET Reset object after it has been used
%
% RESET(OBJ) resets object OBJ to a clean state after it has been used.
%
% Inputs:
%
%   OBJ                     Object to reset.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%     * Initial release



%% Parse arguments



%% Algorithm

resetImpl(obj);
obj.IsSetup = false;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
