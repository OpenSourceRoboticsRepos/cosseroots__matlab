classdef ( Abstract , Hidden ) Joint < robotics.body.Body ...
    & viz.mixin.Drawable
  %% JOINT
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Code of joint
    Code (1, :) char
    
    % Number of generalized position coordinates
    NQ (1, 1) double
    
    % Number of generalized velocities coordinates
    NQdot (1, 1) double
    
    % Number of generalized acceleration coordinates
    NQddot (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Joint(varargin)
      %% JOINT
      
      
      
      % Construct object
      obj@robotics.body.Body();
      obj@viz.mixin.Drawable();
      
      % Set defaults
      set( ...
          obj ...
        , 'Code'  , 'Joint' ...
        , 'NQ'    , 0 ...
        , 'NQdot' , 0 ...
        , 'NQddot', 0 ...
      );
      
      % Set user-provided values
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Sealed )
    
    function q = initialState(obj)
      %% INITIALSTATE
      
      
      
      q = initialStateImpl(obj);
      
      if size(q, 1) == obj.NQ
        q = JointState(q, zeros(obj.NQdot, 1), zeros(obj.NQddot, 1));
        
      end
      
    end
    
    
    function q = randomState(obj)
      %% RANDOMSTATE
      
      
      
      q = randomStateImpl(obj);
      
      if size(q, 1) == obj.NQ
        q = JointState(q, zeros(obj.NQdot, 1), zeros(obj.NQddot, 1));
        
      end
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function n = narginImpl(obj)
      %% NARGINIMPL
      
      
      
      % DRAW(OBJ, T, G, C)
      n = 3;
      
    end
    
    
    function q = initialStateImpl(obj)
      %% INITIALSTATEIMPL
      
      
      
      q_     = zeros(obj.NQ    , 1);
      qdot_  = zeros(obj.NQdot , 1);
      qddot_ = zeros(obj.NQddot, 1);
      
      q = JointState(q_, qdot_, qddot_);
      
    end
    
    
    function q = randomStateImpl(obj)
      %% RANDOMSTATEIMPL
      
      
      
      q_     = rand(obj.NQ    , 1) - 0.5;
      qdot_  = rand(obj.NQdot , 1) - 0.5;
      qddot_ = rand(obj.NQddot, 1) - 0.5;
      
      q = JointState(q_, qdot_, qddot_);
      
    end
    
  end
  
end
