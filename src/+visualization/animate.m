function varargout = animate(mdl, t, q, varargin)
%% ANIMATE
%
% Inputs:
%
%   MDL                     Description of argument MDL
% 
%   T                       Description of argument T
% 
%   Q                       Description of argument Q



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-29
% Changelog:
%   2022-08-29
%       * Initial release



%% Parse arguments

% ANIMATE(MDL, T, Q)
% ANIMATE(MDL, T, Q, Name, Value)
narginchk(3, Inf);

% Extract a figure object from the variable list of arguments
[ax, args, nargs] = axescheck(mdl, t, q, varargin{:});

% ANIMATE(AX, MDL, T, Q)
% ANIMATE(AX, MDL, T, Q, Name, Value)
if ~isempty(ax)
  narginchk(4, Inf);
end

% ANIMATE(___)
% HT = ANIMATE(___)
nargoutchk(0, 1);

% Extract arguments
mdl = args{1};
t   = args{2};
q   = args{3};
args([1,2,3]) = [];



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');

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
t  = t(indt);
nt = numel(t);
q_ = cell(1, nt);
for it = 1:nt
  q__ = repmat(robotics.state.joint(), 1, mdl.NJoints);
  for ij = 1:mdl.NJoints
    q__(ij).q     = q(ij).q(:,indt(it));
    q__(ij).qdot  = q(ij).qdot(:,indt(it));
    q__(ij).qddot = q(ij).qddot(:,indt(it));
  end
  q_{it} = q__;
end



%% Prepare Timer

% Build user data of timer object
tud = struct();
tud.Model = mdl;
tud.Q     = q_;
tud.Time  = t;
tud.NT    = nt;
tud.FPS   = fps;
tud.Axes  = ax;
tud.Title = pop(args, 'Title', @(t_, T) sprintf('$%.2f / %.2f\\mathrm{s}$', t_, T));
tud.HP    = visualization.draw(tud.Model, tud.Time(1), tud.Q{1});

tud.StartFcn = [ ...
  { @animate_cb_start } ...
  , parse_callbacks('StartFcn', pop(args, 'StartFcn', {})) ...
];
tud.UpdateFcn = [ ...
  { @animate_cb_update } ...
  , parse_callbacks('UpdateFcn', pop(args, 'UpdateFcn', {})) ...
];
tud.StopFcn = [ ...
  { @animate_cb_stop } ...
  parse_callbacks('StopFcn', pop(args, 'StopFcn', {})) ...
];

% Create a timer object
ht = timer( ...
    'BusyMode'      , 'queue' ...
  , 'ExecutionMode' , 'fixedRate' ...
  , 'Period'        , prd ... # in seconds
  , 'StartDelay'    , 1 ...   # in seconds
  , 'StartFcn'      , @(varargin) animate_timer_start(varargin{:}) ...
  , 'StopFcn'       , @(varargin) animate_timer_stop(varargin{:}) ...
  , 'TasksToExecute', nt ...
  , 'TimerFcn'      , @(varargin) animate_timer_update(varargin{:}) ...
  , 'UserData'      , tud ...
);



%% Finalization

% HT = ANIMATE(___)
if nargout > 0
  varargout{1} = ht;

% ANIMATE(___)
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
  % Init output
  clbks = cell(size(clbk));
  
  % If given as a cell...
  if iscell(clbk)
    % Loop over every callback and check its a char or function_handle;
    for ifh = 1:numel(clbk)
      % Not the correct data type?
      if ~ ( ischar(clbk{ifh}) || isa(clbk{ifh}, 'function_handle') )
        throwAsCaller(MException('VISUALIZATION:ANIMATE:InvalidFcn', 'All %s callbacks must be char or function_handle.', fcnn));
        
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
    clbks = parse_callbacks(fcnn, {clbk});
    
  end
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
