function x = kinematics(varargin)
%% KINEMATICS
%
% X = KINEMATICS()
%
% X = KINEMATICS(ZETA)
%
% X = KINEMATICS(ZETA, ETA)
%
% X = KINEMATICS(ZETA, ETA, ETADOT)
%
% Inputs:
%
%   ZETA                    6xN array of 6x1 homogeneous variations over N
%                           samples.
%
%   ETA                     6xN array of 6x1 twists over N samples.
%
%   ETADOT                  6xN array of 6x1 accelerations over N samples.
%
% Outputs:
%
%   X                       Structure with fields
%                             ZETA    6xN
%                             ETA     6xN
%                             ETADOT  6xN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-09
% Changelog:
%   20220-08-09
%       * Replace `TWISTUNIT` with `TWISTZERO`
%   2022-08-05
%       * Use `HSLICE` to preserve correct dimensionality of arrays
%   2022-08-03
%       * Remove conversion of vectors to column vectors
%       * Fix incorrect default value of ZETA if no arguments are given
%   2022-07-20
%       * Speed and robustness improvements
%   2022-05-02
%       * Initial release

x = robotics.state.variation.kinematics(varargin{:});

return



%% Initialization

persistent indZeta indEta indEtadot

if isempty(indZeta)
  indZeta   =  0 + [1,2,3,4,5,6];
  indEta    =  6 + [1,2,3,4,5,6];
  indEtadot = 12 + [1,2,3,4,5,6];
end



%% Parse arguments

% KINEMATICS()
% KINEMATICS(ZETA)
% KINEMATICS(ZETA, ETA)
% KINEMATICS(ZETA, ETA, ETADOT)
narginchk(0, 3);

% KINEMATICS(___)
% X = KINEMATICS(___)
nargoutchk(0, 1);

% KINEMATICS()
if nargin < 1 || isempty(zeta)
  zeta = zeros(6, 6);
end

% Number of states
nr = size(zeta, 1);
% Number of samples
nc = size(zeta, 2);

% KINEMATICS(ZETA)
if nargin < 2 || isempty(eta)
  eta = twistzero(nc);
end

% KINEMATICS(ZETA, ETA)
if nargin < 3 || isempty(etadot)
  etadot = twistzero(nc);
end

% KINEMATICS(Y)
% KINEMATICS(Y = [ ZETA ])
% KINEMATICS(Y = [ ZETA ; ETA ])
% KINEMATICS(Y = [ ZETA ; ETA ; ETADOT ])
if nargin == 1
  % KINEMATICS(Y = [ ZETA ; ETA ])
  if nr > 6
    eta = hslice(zeta, 1, indEta);
  end
  
  % KINEMATICS(Y = [ ZETA ; ETA ; ETADOT ])
  if nr > 12
    etadot = hslice(zeta, 1, indEtadot);
  end
  
  % KINEMATICS(Y = ZETA)
  % KINEMATICS(Y = [ ZETA ; ETA])
  % KINEMATICS(Y = [ ZETA ; ETA ; ETADOT ])
  zeta = hslice(zeta, 1, indZeta);
  
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.variation.kinematics' ...
  , 'zeta'  , zeta ...
  , 'eta'   , eta ...
  , 'etadot', etadot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
