function varargout = rod(rod, t, x, q, varargin)
%% ROD Animate the time-evolution of a rod
%
% Use this function to animate the time-evolution of either a clamped-free or a
% free-free rod in space.
%
% Beware that this function pre-calculates the rod centerline and its directors
% before animating to speed up the animation process. Thus, there is a
% noticeable delay between calling this function and seeing the animation. But
% this is intended.
%
% ROD(ROD, T, X, Q) animates the time-evolution of rod ROD over time T with
% proximal state X and elastic coordinates Q.
%
% ROD(ROD, T, X, Q, Name, Value, ...) allows passing additional Name/Value pairs
% to the animation.
%
% ROD(HF, ___) animates the rod into figure HF instead of a new figure.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       1xN array of time values.
%
%   X                       Kinematic state with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   Q                       Elastic joint state with fields
%                             q       ExN
%                             qdot    ExN
%                             qddot   ExN
%
% Optional Name/Value pairs
%
%   FPS                     Frames per second of animation.
%                           Default: 25.
%
%   NDirectors              Number of directors to draw along the rod centerline.
%                           Default: 5.
%
%   NPath                   Number of points on path absicssae to draw.
%                           Default: 101.
%
%   StartFcn                Callback to a function that shall be run when the
%                           animation is started.
%                           This callback can be used to open a VideoWriter
%                           object to save the figure into a video file.
%
%   StopFcn                 Callback to a function that should be run when the
%                           animation ends i.e., after the last frame.
%                           This callback can be used to close a VideoWriter
%                           object.
%
%   UpdateFcn               Callback to a function that should be run after
%                           every frame update.
%                           This callback can be used to read the current frame
%                           and write it to a VideoWriter object.
%
%   TracePoints             Indices of points to trace along the animation. By
%                           default, the proximal and distal points' motion is
%                           traced in the animation.
%                           If empty, no points will be traced.
%                           Default: [1, end].



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-22
% Changelog:
%   2022-08-22
%       * Reduce counter of path coordinates to 53
%       * Change function signature to accept `X, Q` instead of `Y` as input
%       arguments.
%   2022-07-27
%       * Update call to reconstruction passing path coordinate
%   2022-05-02
%       * Update to new syntax using COSSEROOTS.STATE structures
%   2022-04-07
%       * Add title to axes displaying elapsed time and total time
%   2022-03-14
%       * Add passing of time to underlying kinematics/dynamics algorithms
%   2022-03-11
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-05
%       * Inline source code documentation
%   2022-03-01
%       * Update H1 documentation
%   2022-02-21
%       * Fix animation displaying all states at every time value in `T` rather
%       than only those matching the frame rate
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-02-11
%       * Ensure quaternions are normalized before using them
%   2022-01-27
%       * 
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.TFORM2CART` by `TFORM2CART`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2021-12-17
%       * Add name/value-pair `G0` to allow animation of manipulator-like rods
%       while also removing use of parameter `rod.g0`
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-14
%       * Initial release



%% Parse arguments

% ROD(ROD, T, X, Q)
% ROD(ROD, T, X, Q, Name, Value)
narginchk(4, Inf);

% ROD(___)
% HT = ROD(___)
nargoutchk(0, 1);

% Extract a figure object from the variable list of arguments
[hf, args, nargs] = figcheck(rod, t, x, q, varargin{:});
rod = args{1};
t   = args{2};
x   = args{3};
q   = args{4};
args([1,2,3,4]) = [];

% Prepare a figure if none is given
if isempty(hf)
  hf = figure('Visible', 'off');
end



%% Prepare arguments

% Get all variable arguments as keyword arguments
args = KWArgs(args{:});

% Frames per second of animation and timestep per frame.
fps = pop(args, 'FPS', 25);
dt = 1 / fps;
prd = round(dt, 3);

% Vector of timer time stamps
tt = fps2t(fps, t(1), t(end));

% Find indices of time vector that match the best the values in the timer
% values.
[~, indt] = min(abs(t(:) - tt(:).'));

% Reduce time and state vector to only the values matching the timer's times
t = t(indt);
x.g      = x.g(:,indt);
x.eta    = x.eta(:,indt);
x.etadot = x.etadot(:,indt);
q.q     = q.q(:,indt);
q.qdot  = q.qdot(:,indt);
q.qddot = q.qddot(:,indt);
nt = numel(t);



%% Prepare data

% Path abscissae
ns = pop(args, 'NPath', 53);
s = linspace(0, 1, ns);

% Indices of directors
nd = pop(args, 'NDirectors', 5);
idxR = fix(linspace(1, ns, nd));

% Indices of trace points
idxTP = pop(args, 'TracePoints', [1, ns]);
% Negative numbers will be converted to indices starting at the end
idxTP(idxTP < 0) = ns + idxTP(idxTP < 0) + 1;
% And a nice counter of trace points
ntp = numel(idxTP);

% Array of evaluated rod orientations and rod centerline positions over time
% Coordinate x Space x Time
yf = nan(4 + 3, ns, nt);

% Prepare all data
parfor it = 1:nt
  % Build state vector
  x_ = cosseroots.state.kinematics(x.g(:,it), x.eta(:,it));
  q_ = cosseroots.state.joint(q.q(:,it), q.qdot(:,it));
  
  % Reconstruct rod shape
  ys = cosseroots.kinematics.reconstruction(rod, t(it), xk, xj, s);
  xs = cosseroots.state.kinematics(ys);
  
  % Extract components of rotation and path
  Qs = tform2quat(xs.g);
  rs = tform2trans(xs.g);
  
  % And stack data into array
  yf(:,:,it) = cat( ...
      1 ...
    , Qs ...
    , rs ...
  );
  
end

% Build user data of timer object
tud = struct();
tud.Rod = rod;
tud.Figure = hf;
tud.State = yf;
tud.Path = s;
tud.NS = ns;
tud.TracePoints = idxTP;
tud.NTP = ntp;
tud.Directors = idxR;
tud.FPS = fps;
tud.Time = t;
tud.Title = pop(args, 'Title', @(t_, T) sprintf('$%.2f / %.2f\\mathrm{s}$', t_, T));

tud.StartFcn = [ ...
  { @timer_start_figure } ...
  , parse_callbacks('StartFcn', pop(args, 'StartFcn', {})) ...
];
tud.UpdateFcn = [ ...
  { @timer_update_rodplot } ...
  , parse_callbacks('UpdateFcn', pop(args, 'UpdateFcn', {})) ...
];
tud.StopFcn = [ ...
  parse_callbacks('StopFcn', pop(args, 'StopFcn', {})) ...
];

% Create a timer object
ht = timer( ...
    'BusyMode', 'drop' ...
  , 'ExecutionMode', 'fixedSpacing' ...
  , 'Period', prd ...       # in seconds
  , 'StartDelay', 1 ...     # in seconds
  , 'StartFcn', @(varargin) cb_timer_start(varargin{:}) ...
  , 'StopFcn',  @(varargin) cb_timer_stop(varargin{:}) ...
  , 'TasksToExecute', nt ...
  , 'TimerFcn', @(varargin) cb_timer_update(varargin{:}) ...
  , 'UserData', tud ...
);



%% Finalization

% HT = ROD(___)
if nargout > 0
  varargout{1} = ht;

% ROD(___)
else
  start(ht);
  
end


end


function clbks = parse_callbacks(fcnn, clbk)
%% PARSE_CALLBACKS



% Default start callback: empty/does nothing
clbks = {};

% Loop over all given callbacks
if ~isempty(clbk)
  clbks = cell(size(clbk));
  
  % If given as a cell...
  if iscell(clbk)
    % Loop over every callback and check its a char or function_handle;
    for ifh = 1:numel(clbk)
      % Not the correct data type?
      if ~ ( ischar(clbk{ifh}) || isa(clbk{ifh}, 'function_handle') )
        throwAsCaller(MException('PHILIPPTEMPEL:MATLAB_TOOLING:ANIM2D:InvalidStartFcn', 'All %s callbacks must be char or function_handle.', fcnn));
        
      end

      % Convert char functions to actual callable functions
      if ischar(clbk{ifh})
        clbks{ifh} = @(ax, plt, idx) eval(clbk{ifh});
        
      % Move function_handles right to the return value
      else
        clbks{ifh} = clbk{ifh};
        
      end
      
    end
    
  % Not a cell, then make it one
  else
    clbks = {clbk};
    
  end
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
