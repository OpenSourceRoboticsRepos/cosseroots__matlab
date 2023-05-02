function q = configurationRand(obj, varargin)
%% CONFIGURATIONRAND
%
% CONFIGURATIONRAND(OBJ)
%
% CONFIGURATIONRAND(OBJ, S)



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% CONFIGURATIONRAND(OBJ)
% CONFIGURATIONRAND(OBJ, S)
narginchk(1, 2);

% CONFIGURATIONRAND(___)
% Q = CONFIGURATIONRAND(___)
nargoutchk(0, 1);

prepareObjectForUse(obj);



%% Algorithm

q = zeros(obj.PositionNumber, 1);

for ib = 1:obj.NumBody
  a = obj.PositionMap(ib,:);
  q(a(1):a(2)) = configurationRand(obj.Joint{ib}, varargin{:});
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
