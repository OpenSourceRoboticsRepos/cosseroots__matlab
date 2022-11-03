classdef SimulationEngine < smms.internal.Base
  %% SIMULATIONENGINE
  
  
  
  %% CLASS PROPERTIES
  properties ( Constant, Access = protected )
    
    Instance = SimulationEngine()
    
  end
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Dynamics solver object
    Solver
    
    % Kinematic tree used in the engine
    Tree
    
    % Time span of integration
    TimeSpan (1, 2) double {mustBeFinite} = [ 0.0 , 1.0 ]
    
    % Step size of integration
    StepSize (1, 1) double {mustBePositive,mustBeFinite} = 50 * 1e-3
    
    % Initial states of simulation
    Q0
    Q0dot
    Q0ddot
    
    % Body forces function
    BodyForcesFun
    
  end
  
  
  
  %% PUBLIC DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    CurrentTime
    
  end
  
  
  
  %% SMMS INTERNAL PROPERTIES
  properties ( Access = {?smms.internal.InternalAccess} )
    
    % Number of time steps to perform
    MaxTimeStep
    
    % Current time step
    CurrentTimeStep
    
    % To keep track of simulation output
    Time
    Q
    Qdot
    Qddot
    Fext
    
    PositionNumber (1, 1) double
    VelocityNumber (1, 1) double
    
    % Size of data chunks to append to Q, QDOT, QDDOT when data limit is reached
    ChunkSize (1, 1) double
    
    % Array of times per time integration step
    ElapsedTimes
    
    Statistics
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods ( Access = protected )
    
    function obj = SimulationEngine(varargin)
      %% SIMULATIONENGINE
      
      
      setProperties(obj, nargin, varargin{:});
      
    end
    
  end
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    function obj = instance()
      %% INSTANCE
      
      
      obj = SimulationEngine.Instance;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Solver(obj, v)
      %% SET.SOLVER
      
      
      validateattributes(v, {'Solver'}, {'nonempty'}, 'set.Solver', 'Solver');
      
      obj.Solver = v;
      
    end
    
    
    function set.TimeSpan(obj, v)
      %% SET.TIMESPAN
      
      
      validateattributes(v, {'numeric'}, {'increasing'}, 'set.TimeSpan', 'TimeSpan');
      
      obj.TimeSpan = reshape(v, 1, 2);
      
    end
    
    
    function set.Tree(obj, v)
      %% SET.TREE
      
      
      validateattributes(v, {'SMMS'}, {'nonempty'}, 'set.Tree', 'Tree');
      
      obj.Tree = v;
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.CurrentTime(obj)
      %% GET.CURRENTTIME
      
      
      v = ( obj.CurrentTimeStep - 1 ) *  obj.StepSize;
      
    end
    
  end
  
  
  
  %% ENGINE METHODS
  methods ( Sealed )
    
    function t = currentTime(obj)
      %% CURRENTTIME
      
      
      t = ( obj.CurrentTimeStep - 1 ) * obj.StepSize;
      
    end
    
    
    function f = isDone(obj)
      %% ISDONE
      
      
      
      f = obj.CurrentTimeStep > obj.MaxTimeStep;
      
    end
    
    
    function initialize(obj, rbt, q0, q0dot, q0ddot)
      %% INITIALIZE
      
      
      % INITIALIZE(OBJ, TREE, Q0)
      % INITIALIZE(OBJ, TREE, Q0, Q0DOT)
      % INITIALIZE(OBJ, TREE, Q0, Q0DOT, Q0DDOT)
      narginchk(3, 5);
      
      % INITIALIZE(OBJ, TREE, Q0)
      if nargin < 4 || isempty(q0dot)
        q0dot = zeros(rbt.VelocityNumber, 1);
      end
      
      % INITIALIZE(OBJ, TREE, Q0, Q0DOT)
      if nargin < 5 || isempty(q0ddot)
        q0ddot = 0 .* q0dot;
      end
      
      obj.Tree   = rbt;
      obj.Q0     = q0;
      obj.Q0dot  = q0dot;
      obj.Q0ddot = q0ddot;
      
    end
    
    
    function step(obj)
      %% STEP
      
      
      % Ensure object is set-up for use
      setup(obj);
      
      % Step through the solver
      stepImpl(obj);
      
    end
    
    
    function simulate(obj, rbt, q0, varargin)
      %% SIMULATE
      
      
      % SIMULATE(OBJ, TREE, Q0)
      % SIMULATE(OBJ, TREE, Q0, Q0DOT)
      % SIMULATE(OBJ, TREE, Q0, Q0DOT, Q0DDOT)
      narginchk(3, 5);
      
      % Setup simulation engine
      initialize(obj, rbt, q0, varargin{:});
      
      % Reset engine
      reset(obj);
      
      % And set up engine
      setup(obj);
      
      % MATLAB's way of doing a do-while block
      while true
        % Step the simulation engine
        step(obj);
        
        % Check if simulation is done
        if isDone(obj)
          fprintf('\n');
          
          break;
          
        end
        
      end
      
    end
    
    
    function [q, qdot, qddot] = state(obj)
      %% STATE
      
      
      cnt = obj.CurrentTimeStep;
      
      % Q = STATE(___)
      % [Q, QDOT] = STATE(___)
      % [Q, QDOT, QDDOT] = STATE(___)
      q = obj.Q(:,cnt);
      
      % [Q, QDOT] = STATE(___)
      if nargout > 1
        qdot = obj.Qdot(:,cnt);
      end
      
      % [Q, QDOT, QDDOT] = STATE(___)
      if nargout > 2
        qddot = obj.Qddot(:,cnt);
      end
      
    end
    
    
    function [t, q, qdot, qddot, fext] = output(obj)
      %% OUTPUT
      
      
      narginchk(1, 1);
      % [T, Q] = OUTPUT(___)
      % [T, Q, QDOT] = OUTPUT(___)
      % [T, Q, QDOT, QDDOT] = OUTPUT(___)
      % [T, Q, QDOT, QDDOT, FEXT] = OUTPUT(___)
      nargoutchk(2, 5);
      
      % Get current time step
      cnt = obj.CurrentTimeStep;
      
      % [T, Q] = OUTPUT(___)
      % [T, Q, QDOT] = OUTPUT(___)
      % [T, Q, QDOT, QDDOT] = OUTPUT(___)
      % [T, Q, QDOT, QDDOT, FEXT] = OUTPUT(___)
      t = obj.Time(1:cnt);
      q = obj.Q(:,1:cnt);
      
      % [T, Q, QDOT] = OUTPUT(___)
      if nargout > 2
        qdot = obj.Qdot(:,1:cnt);
      end
      
      % [T, Q, QDOT, QDDOT] = OUTPUT(___)
      if nargout > 3
        qddot = obj.Qddot(:,1:cnt);
      end
      
      % [T, Q, QDOT, QDDOT, FEXT] = OUTPUT(___)
      if nargout > 4
        fext = obj.Fext(:,:,1:cnt);
      end
      
    end
    
    
    function Fext = bodyForces(obj, q, qdot)
      %% BODYFORCES Calculate forces on body 
      %
      % BODYFORCES(OBJ, Q)
      %
      % BODYFORCES(OBJ, Q, QDOT)
      
      
      % BODYFORCES(OBJ, Q)
      % BODYFORCES(OBJ, Q, QDOT)
      narginchk(3, 4);
      
      % BODYFORCES(OBJ, Q)
      if nargin < 3 || isempty(qdot)
        qdot = zeros(obj.VelocityNumber, 1);
      end
      
%       % Calculate kinematics of bodies
%       [T_, eta_] = forwardRNEA(obj.Tree, q, qdot);
      
      % Call internal implementation for the calculation of body forces
      Fext = bodyForcesImpl(obj, q, qdot);
      
    end
    
    
    function t = elapsedTime(obj)
      %% ELAPSEDTIME
      
      
      t = sum(elapsedTimes(obj));
      
    end
    
    
    function ts = elapsedTimes(obj)
      %% ELAPSEDTIMES
      
      
      ts = obj.ElapsedTimes(1:(obj.CurrentTimeStep - 1));
      
    end
    
    
    function s = statistics(obj)
      %% STATISTICS
      
      
      s = struct();
      s_ = cat(1, obj.Statistics{:});
      k = obj.Solver.StatisticsKeys;
      nk = numel(k);
      for ik = 1:nk
        s.(k{ik}) = cat(2, s_{1:(obj.CurrentTimeStep - 1),ik});
      end
      
    end
    
  end
  
  
  %% CONCRETE METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      obj.PositionNumber = obj.Tree.PositionNumber;
      obj.VelocityNumber = obj.Tree.VelocityNumber;
      
      % Calculate total number of states
      obj.MaxTimeStep = max(1, ceil(diff(obj.TimeSpan) ./ obj.StepSize));
      obj.ChunkSize   = min(obj.MaxTimeStep, floor(2^11 / obj.VelocityNumber));
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      % Local variables for quicker use
      chunk = obj.ChunkSize;
      
      % Set time stepping information
      obj.CurrentTimeStep = 1;
      cnt = obj.CurrentTimeStep;
      
      % Get initial values
      u0     = obj.Q0;
      u0dot  = obj.Q0dot;
      u0ddot = obj.Q0ddot;
      
      % Initialize state arrays to the a reasonable data size
      obj.Time  = NaN(1, chunk);
      obj.Q     = zeros(numel(u0)    , chunk, 'like', u0);
      obj.Qdot  = zeros(numel(u0dot) , chunk, 'like', u0dot);
      obj.Qddot = zeros(numel(u0ddot), chunk, 'like', u0ddot);
      obj.Fext  = zeros(6, obj.Tree.NumBody, chunk);
      
      % Initialize statistics array
      obj.ElapsedTimes = NaN(1, chunk);
      obj.Statistics = cell(1, chunk);
      
      % And set initial values
      obj.Time(cnt)    = obj.TimeSpan(1);
      obj.Q(:,cnt)     = u0;
      obj.Qdot(:,cnt)  = u0dot;
      obj.Qddot(:,cnt) = u0ddot;
      
    end
    
    
    function stepImpl(obj)
      %% STEPIMPL
      
      
      % Current time index and current time
      cnt = obj.CurrentTimeStep;
      
      % Get current system state
      [q, qdot, qddot] = state(obj);
      
      % Reset system i.e., remove all external forces etc.
      reset(obj.Tree);
      
      % Calculate actuation forces in system
      fext_ = bodyForces(obj, q, qdot);
      
      fprintf('.');
      if mod(cnt, 50) == 0
        fprintf('\n');
      elseif mod(cnt, 10) == 0
        fprintf(' ');
      end
      
      % Increase buffer if needed
      if cnt >= size(obj.Q, 2)
        chunk = obj.ChunkSize;
        obj.Time  = [ obj.Time  , NaN(1, chunk)                    ];
        obj.Q     = [ obj.Q     , zeros(obj.PositionNumber, chunk) ];
        obj.Qdot  = [ obj.Qdot  , zeros(obj.VelocityNumber, chunk) ];
        obj.Qddot = [ obj.Qddot , zeros(obj.VelocityNumber, chunk) ];
        obj.Fext  = cat(3, obj.Fext, zeros(6, obj.Tree.NumBody, chunk));
        
        obj.ElapsedTimes = [ obj.ElapsedTimes, NaN(1, chunk) ];
        obj.Statistics   = [ obj.Statistics , cell(1, chunk) ];
      end
      
      % Step the engine with the configured time step size
      tstart = tic();
      [obj.Q(:,cnt+1), obj.Qdot(:,cnt+1), obj.Qddot(:,cnt+1)] = step(obj.Solver, q, qdot, qddot, fext_);
      
      % Store additional time-step related data
      obj.ElapsedTimes(cnt) = toc(tstart);
      obj.Fext(:,:,cnt) = fext_;
      obj.Time(cnt+1) = obj.Time(cnt) + obj.StepSize;
      obj.Statistics{cnt} = statistics(obj.Solver);
      
      % Finally, advance step counter after doing a time step
      obj.CurrentTimeStep = cnt + 1;
      
    end
    
    
    function Fext = bodyForcesImpl(obj, q, qdot)
      %% BODYFORCESIMPL
      
      
      % Initialize external forces
      Fext = zeros(6, obj.Tree.NumBody);
      
      % Evaluate callback if it exists
      if ~isempty(obj.BodyForcesFun)
        Fext = obj.BodyForcesFun(obj, obj.Tree, q, qdot);
      end
      
    end
    
  end
  
end
