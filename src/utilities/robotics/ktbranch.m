function b = ktbranch(varargin)%#codegen
%% KTBRANCH Create a kinematic tree branch
%
% B = KTBRANCH() creates an empty kinematic tree branch
%
% B = KTBRANCH(Name, Value, ...) sets name/value pairs of the kinematic tree
% branch.
%
% Name/value pairs
%
%   Parent                  Scalar index of parent body, 0 (zero) if attached to
%                           world.
%
%   Children                1xN array of indices of child bodies.
%
%   GTree                   7x1 kinematic transformation from joint's parent
%                           body to the joint's associated body.
%
%   GBody                   7x1 kinematic transformation from joint to
%                           associated body.
%
% Outputs:
%
%   B                       Structure representing the kinematic branch.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% KTBRANCH()
% KTBRANCH(Name, Value, ...)
narginchk(0, Inf);

% KTBRANCH(Name, Value, ...)
if nargin > 0
  narginchk(2, Inf);
end

% KTBRANCH(___)
% B = KTBRANCH(___)
nargoutchk(0, 1);



%% Algorithm

% Build structure
b = struct( ...
    'Parent'  , 0 ...
  , 'Children', [] ...
  , 'GTree'   , tformunit() ...
  , 'GBody'   , tformunit() ...
);

% Merge with user proivded data
if nargin > 0
  b = mergestructs(b, cell2struct(varargin(2:2:end), varargin(1:2:end), 2));
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
