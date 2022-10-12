function setup(obj)
%% SETUP Sets up an object for use
%
% SETUP(OBJ) sets up object OBJ for first-time use. This function is
% automatically called for any of the object's calculation functions.
%
% Inputs:
%
%   OBJ                     Object to set up.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%     * Initial release



%% Parse arguments

% SETUP(OBJ)
narginchk(1, 1);

% SETUP(___)
nargoutchk(0, 0);



%% Algorithm

if ~obj.IsSetup
  setupImpl(obj);
  
  obj.IsSetup = true;
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
