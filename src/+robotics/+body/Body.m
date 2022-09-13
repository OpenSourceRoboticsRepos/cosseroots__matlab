classdef ( Abstract ) Body < handle ...
    & matlab.mixin.SetGet
  %% BODY
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Function handle to evaluate external forces
    ExternalForce (1, :)
    
  end
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Spatial inertia matrix
    SpatialInertiaMatrix (6, 6) double
    
  end
  
  
  
  %% DEPENDENT PROPERTIES
  properties ( Dependent , Hidden )
    
    % Linear mass
    Mass (1, 1) double
    
    % Linear mass matrix
    MassMatrix (3, 3) double
    
    % Rotation moment of inertia matrix
    MomentOfInertia (3, 3) double
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Visual shape object
    VisualShape (1, :)
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Body(varargin)
      %% BODY
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      % Construct object
      obj@handle();
      obj@matlab.mixin.SetGet();
      
      % Set defaults
      set( ...
          obj ...
        , 'ExternalForce'        , robotics.force.discrete.DiscreteForce() ...
        , 'SpatialInertiaMatrix' , zeros(6, 6) ...
        , 'VisualShape'          , [] ...
      );
      
      % Set user-provided values
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Mass(obj)
      %% MASS
      
      
      
      v = obj.SpatialInertiaMatrix(6,6);
      
    end
    
    
    function v = get.MassMatrix(obj)
      %% GET.MASSMATRIX
      
      
      
      v = obj.SpatialInertiaMatrix([4,5,6],[4,5,6]);
      
    end
    
    
    function v = get.MomentOfInertia(obj)
      %% GET.MOMENTOFINERTIA
      
      
      
      v = obj.SpatialInertiaMatrix([1,2,3],[1,2,3]);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.ExternalForce(obj, v)
      %% EXTERNALFORCE
      
      
      
      % Set parent on external force if the force exists and has that property
      if ~isempty(v) && isprop(v, 'Parent')
        v.Parent = obj;
      end
      
      obj.ExternalForce = v;
      
    end
    
  end
  
end
