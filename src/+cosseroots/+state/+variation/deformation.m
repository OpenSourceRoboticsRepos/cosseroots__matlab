function x = deformation(varargin)
%% DEFORMATION
%
% X = DEFORMATION()
%
% X = DEFORMATION(XI)
%
% X = DEFORMATION(XI, XIDOT)
%
% X = DEFORMATION(XI, XIDOT, XIDDOT)
%
% Inputs:
%
%   XI                      6xN array of 6x1 deformation positions over N
%                           samples.
%
%   XIDOT                   6xN array of 6x1 deformation velocities over N
%                           samples.
%
%   XIDDOT                  6xN array of 6x1 deformation accelerations over N
%                           samples.
%
% Outputs:
%
%   X                       Structure with fields
%                             XI      6xN
%                             XIDOT   6xN
%                             XIDDOT  6xN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-05
% Changelog:
%   2022-08-05
%       * Change default value of XIDOT and XIDDOT if not given. They now will
%       match the size of XI
%   2022-08-03
%       * Remove conversion of vectors to column vectors
%   2022-07-20
%       * Speed and robustness improvements
%   2022-05-02
%       * Initial release

x = robotics.state.variation.deformation(varargin{:});

return



%% Parse arguments

% DEFORMATION()
% DEFORMATION(XI)
% DEFORMATION(XI, XIDOT)
% DEFORMATION(XI, XIDOT, XIDDOT)
narginchk(0, 3);

% DEFORMATION(___)
% X = DEFORMATION(___)
nargoutchk(0, 1);

% DEFORMATION()
if nargin < 1 || isempty(xi)
  xi = zeros(6, 1);
end

% DEFORMATION(XI)
if nargin < 2 || isempty(xidot)
  xidot = 0 .* xi;
end

% DEFORMATION(XI, XIDOT)
if nargin < 3 || isempty(xiddot)
  xiddot = 0 .* xi;
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.variation.deformation' ...
  , 'xi'      , xi ...
  , 'xidot'   , xidot ...
  , 'xiddot'  , xiddot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
