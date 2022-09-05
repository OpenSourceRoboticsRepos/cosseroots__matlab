function x = effort(varargin)
%% EFFORT
%
% X = EFFORT(F)
%
% X = EFFORT(F, QA)
%
% Inputs:
%
%   F                       6xN array of generalized forces.
% 
%   QA                      KxN array of generalized joint forces.
%
% Outputs:
%
%   X                       Structure with fields
%                             F  	6xN
%                             Q   KxN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-05
% Changelog:
%   2022-08-05
%       * Use `HSLICE` to preserve correct dimensionality of arrays
%   2022-08-03
%       * Remove conversion of vectors to column vectors
%   2022-07-20
%       * Speed and robustness improvements
%   2022-05-02
%       * Initial release

x = robotics.state.variation.effort(varargin{:});

return



%% Initialization

persistent indF indQ

if isempty(indF)
  indF = 0 + [1,2,3,4,5,6];
  indQ = 6 + 1;
end



%% Parse arguments

% EFFORT()
% EFFORT(F)
% EFFORT(F, QA)
narginchk(1, 2);

% EFFORT(___)
% X = EFFORT(___)
nargoutchk(0, 1);

% EFFORT()
if nargin < 1 || isempty(f)
  f = zeros(6, 1);
end

% Number of states
nr = size(f, 1);
% Number of samples
nc = size(f, 2);

% EFFORT(F)
if nargin < 2 || isempty(qa)
  qa = zeros(0, nc);
end

% EFFORT(Y)
if nargin == 1
  % EFFORT(Y = [ F ; QA ])
  if nr > 6
    qa = hslice(f, 1, indQ:nr);
  end
  
  % EFFORT(Y = F)
  % EFFORT(Y = [ F ; QA ])
  f = hslice(f, 1, indF);
  
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.variation.effort' ...
  , 'f', f ...
  , 'qa', qa ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
