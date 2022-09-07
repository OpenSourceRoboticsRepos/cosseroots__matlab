function xout = makestate(tp, varargin)
%% MAKESTATE Make a state of a certain type
%
% X = MAKESTATE(TP) makes default state X of type TP.
%
% X = MAKESTATE(TP, XIN) uses values in XIN to pre-populate the state X.
%
% Inputs:
%
%   TP                      String representing the type of state to create
%
%   XIN                     NxM array of values to pre-populate X with.
%
% Outputs:
%
%   X                       State vector/array.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-06
% Changelog:
%   2022-09-06
%       * Initial release



%% Parse arguments

% MAKESTATE(TP, ...)
narginchk(1, Inf);

% MAKESTATE(___)
% X = MAKESTATE(___)
nargoutchk(0, 1);



%% Algorithm

% Lower-case the type
tp = char(lower(tp));

% Initialize state
xout = -1;

% Kinematic state
if isequal(tp, 'kinematics')
  xout = makestate_k(varargin{:});
  
% Joint state
elseif isequal(tp,  'joint')
  xout = makestate_j(varargin{:});
  
% Deformation state
elseif isequal(tp, 'deformation')
  xout = makestate_d(varargin{:});
  
% Effort state
elseif isequal(tp, 'effort')
  xout = makestate_e(varargin{:});

% Kinematic variation state
elseif isequal(tp, 'kinematicsvariation')
  xout = makestate_vk(varargin{:});

% Kinematic variation state
elseif isequal(tp, 'jointvariation')
  xout = makestate_vj(varargin{:});

% Kinematic variation state
elseif isequal(tp, 'deformationvariation')
  xout = makestate_vd(varargin{:});

% Kinematic variation state
elseif isequal(tp, 'effortvariation')
  xout = makestate_ve(varargin{:});
  
end

% Default fallback if no result was defined
if numel(xout) == 1 && xout == -1
  throw(MException('ROBOTIC:UTILITIES:MAKESTATE:InvalidStateType', 'Invalid state type %s given.', tp));
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
