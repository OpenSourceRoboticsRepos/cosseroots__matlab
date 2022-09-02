classdef CylindricalTube < geometry.Geometry ...
    & geometry.Spatial
  %% CYLYNDRICALTUBE
  %
  % CYLYNDRICALTUBE(RINNER, ROUTER, HEIGHT)
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    InnerRadius (1, 1) double
    
    OuterRadius (1, 1) double
    
    Height      (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = CylindricalTube(varargin)
      %% CYLINDRICALTUBE
      
      
      
      % Construct object
      obj@geometry.Geometry();
      obj@geometry.Spatial();
      
      % Set defaults
      set( ...
          obj ...
        , 'Dimensions', ones(1, 3) ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
        
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.InnerRadius(obj)
      %% GET.INNERRADIUS
      
      
      
      v = obj.Dimensions(1);
      
    end
    
    
    function v = get.OuterRadius(obj)
      %% GET.OUTERRADIUS
      
      
      
      v = obj.Dimensions(2);
      
    end
    
    
    function v = get.Height(obj)
      %% GET.HEIGHT
      
      
      
      v = obj.Dimensions(3);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.InnerRadius(obj, v)
      %% SET.INNERRADIUS
      
      
      
      obj.Dimensions(1) = v;
      
    end
    
    
    function set.OuterRadius(obj, v)
      %% SET.OUTERRADIUS
      
      
      
      obj.Dimensions(2) = v;
      
    end
    
    
    function set.Height(obj, v)
      %% SET.HEIGHT
      
      
      
      obj.Dimensions(3) = v;
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function it = inertiatensorImpl(obj)
      %% INERTIATENSORIMPL
      
      
      
      % Get all dimensions
      dims = obj.Dimensions;
      
      % And split
      ri = dims(1);
      ro = dims(2);
      h  = dims(3);
      
      % Pre-calculate various products
      ri2 = ri * ri;
      ro2 = ro * ro;
      h2   = h * h;

      it = 1 / 12 * m * diag([ 3 * ( ri2 + ro2) + h2 , 3 * ( ri2 + ro2 ) + h2 , 6 * ( ri2 + rr2r2 ) ]);
      
    end
    
  end
  
end
