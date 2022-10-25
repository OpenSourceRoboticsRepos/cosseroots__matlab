classdef ( Abstract, Hidden ) Solver < smms.internal.Algorithm
  %% SOLVER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Time span of integration
    Timespan (1, 2) double {mustBeFinite} = [ 0.0 , 1.0 ]
    
    % Fixed step size of simulator
    StepSize (1, 1) double {mustBeNonnegative,mustBeReal} = 50 * 1e-3
    
  end
  
  
  
  %% READ-ONLY BY CHILDREN PROPERTIES
  properties ( GetAccess = protected, SetAccess = private )
    
    % SMMS tree object
    Tree
    
    % Number of position and velocity states
    PositionNumber (1, 1) double
    VelocityNumber (1, 1) double
    
    % Number of steps
    NumStep (1, 1) uint32 = 1
    
    % Counter of how many times `STEP` was called
    CurrentStep = 0
    
    % Size of
    ChunkSize (1, 1) double = 100
    
    % Cell array of initial states
    InitialState (1, 3) cell = cell(1, 3);
    
    % States of the solver after the time-integration step
    U
    Udot
    Uddot
    
    ElapsedTimes
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Timespan(obj, v)
      %% SET.TIMESPAN
      
      
      validateattributes(v, {'numeric'}, {'increasing'}, 'Timespan');
      
      obj.Timespan = reshape(v, 1, 2);
      
    end
    
  end
  
  
  
  %% FINAL PUBLIC METHODS
  methods ( Sealed )
    
    function initialize(obj, tree, u, udot, uddot)
      %% INITIALIZE
      
      
      % INITIALIZE(OBJ, TREE, U)
      % INITIALIZE(OBJ, TREE, U, UDOT)
      % INITIALIZE(OBJ, TREE, U, UDOT, UDDOT)
      narginchk(2, 5);
      
      % INITIALIZE(OBJ, TREE, U)
      if nargin < 4 || isempty(udot)
        udot = zeros(tree.VelocityNumber, 1);
      end
      
      % INITIALIZE(OBJ, TREE, U, UDOT)
      if nargin < 5 || isempty(uddot)
        uddot = zeros(tree.VelocityNumber, 1);
      end
      
      % Store tree object
      obj.Tree = tree;
      
      % Store initial values
      obj.InitialState = { u , udot , uddot };
      
    end
    
    
    function f = isDone(obj)
      %% ISDONE
      
      
      % Make sure object is set up
      setup(obj);
      
      % Done if the current step equals the number of total steps (or more)
      f = obj.CurrentStep >= obj.NumStep;
      
    end
    
    
    function t = elapsedTime(obj)
      %% ELAPSEDTIME
      
      
      t = sum(elapsedTimePerStep(obj));
      
    end
    
    
    function t = elapsedTimePerStep(obj)
      %% ELAPSEDTIMEPERSTEP
      
      
      t = obj.ElapsedTimes(1:obj.CurrentStep);
      
    end
    
  end
  
  
  
  %% FINAL ALGORITHM METHODS
  methods ( Sealed, Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      % Store number of position and velocity states locally in object
      obj.PositionNumber = obj.Tree.PositionNumber;
      obj.VelocityNumber = obj.Tree.VelocityNumber;
      
      % Calculate total number of states
      obj.NumStep   = ceil(diff(obj.Timespan) / obj.StepSize);
      obj.ChunkSize = min(obj.NumStep, floor(2^11 / obj.VelocityNumber));
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      % Local variables for quicker use
      chunk = obj.ChunkSize;
      
      % Set current step to "1"
      obj.CurrentStep = 1;
      cnt = obj.CurrentStep;
      
      % Get initial values
      [u0, u0dot, u0ddot] = deal(obj.InitialState{:});
      
      % Initialize state arrays to the a reasonable data size
      obj.U     = zeros(numel(u0)    , chunk, 'like', u0);
      obj.Udot  = zeros(numel(u0dot) , chunk, 'like', u0dot);
      obj.Uddot = zeros(numel(u0ddot), chunk, 'like', u0ddot);
      
      % Initialize elapsed times array
      obj.ElapsedTimes = zeros(1, chunk);
      
      % And set initial values
      obj.U(:,cnt)     = u0;
      obj.Udot(:,cnt)  = u0dot;
      obj.Uddot(:,cnt) = u0ddot;
      
    end
    
    
    function stepImpl(obj)
      %% STEPIMPL
      
      
      % Current index of time integration
      cnt = obj.CurrentStep;
      
      % Get current state
      [q, qdot] = state(obj);
      
      % Run control loop of the system
      control(obj.Tree, ( cnt - 1 ) * obj.StepSize, q, qdot);
      
      % Do the actual timestep integration to get the next displacement,
      % velocity, and acceleration by also recording its execution time
      tstart = tic();
      [obj.U(:,cnt+1), obj.Udot(:,cnt+1), obj.Uddot(:,cnt+1)] = timestepImpl(obj, u, udot, uddot);
      obj.ElapsedTimes(cnt) = toc(tstart);
      
      % Advance step counter after calling the `STEP` method
      obj.CurrentStep = cnt + 1; 
      
      % Check our state holding array is big enough
      if size(obj.U, 2) <= obj.CurrentStep
        chunk = obj.ChunkSize;
        obj.U     = [ obj.U     , zeros(obj.PositionNumber, chunk) ];
        obj.Udot  = [ obj.Udot  , zeros(obj.VelocityNumber, chunk) ];
        obj.Uddot = [ obj.Uddot , zeros(obj.VelocityNumber, chunk) ];
        obj.ElapsedTimes = [ obj.ElapsedTimes, zeros(1, chunk) ];
        
      end
      
    end
    
  end
  
  
  
  %% ABSTRACT SOLVER METHODS
  methods ( Abstract , Access = protected )
    
    varargout = timestepImpl(obj)
      %% TIMESTEPIMPL
    
  end
  
end
