classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Joint < robotics.body.Body ...
    & matlab.mixin.Drawable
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
    
    % Initial state of joint
    Q0 (1, 1) struct
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Joint(varargin)
      %% JOINT
      
      
      
      % Construct object
      obj@robotics.body.Body();
      obj@matlab.mixin.Drawable();
      
      % Set defaults
      set( ...
          obj ...
        , 'Code'  , 'Joint' ...
        , 'NQ'    , 0 ...
        , 'NQdot' , 0 ...
        , 'NQddot', 0 ...
        , 'Q0'    , robotics.state.joint() ...
      );
      
      % Set user-provided values
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function hp = drawImpl(obj, ax, g, q, varargin)
      %% DRAWIMPL
      
      
      
      hp = gobjects(1, 0);
      
    end
    
    
    function redrawImpl(obj, hp, g, q, varargin)
      %% REDRAWIMPL
    end
    
  end
  
end
