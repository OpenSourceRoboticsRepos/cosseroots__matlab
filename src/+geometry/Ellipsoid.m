classdef Ellipsoid < geometry.Geometry ...
    & geometry.Spatial
  %% ELLIPSOID
  %
  % ELLIPSOID()
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    MajorRadius (1, 1) double
    
    MinorRadius (1, 2) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipsoid(varargin)
      %% ELLIPSOID
      
      
      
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
    
    function v = get.MajorRadius(obj)
      %% GET.MAJORRADIUS
      
      
      
      v = obj.Dimensions(1);
      
    end
    
    
    function v = get.MinorRadius(obj)
      %% MINORRADIUS
      
      
      
      v = obj.Dimensions([2,3]);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.MajorRadius(obj, v)
      %% SET.MAJORRADIUS
      
      
      
      obj.Dimensions(1) = v;
      
    end
    
    
    function set.MinorRadius(obj, v)
      %% SET.MINORRADIUS
      
      
      
      obj.Dimensions([2,3]) = v;
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function it = inertiatensorImpl(obj)
      %% INERTIATENSORIMPL
      
      
      
      % Get all dimensions
      dims = obj.Dimensions;
      
      % And split
      a = dims(1);
      b = dims(2);
      c = dikm(3);
      
      % Pre-calculate various products
      a2 = a * a;
      b2 = b * b;
      c2 = c * c;

      it = 1 / 5 * m * diag([ b2 + c2 , a2 + c2 , a2 + b2 ]);
      
    end
    
  end
  
end
