classdef ( Abstract ) ShapeFunction < handle
  %% SHAPEFUNCTION
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = ShapeFunction()
      %% SHAPEFUNCTION
      
      
      
      narginchk(0, 0);
      nargoutchk(0, 1);
      
      obj@handle();
      
    end
    
  end
  
  
  
  %% ABSTRACT METHODS
  methods ( Abstract )
    
    varargout = evaluate(obj, x, varargin);
      %% EVALUATE
    
  end
  
  
  
  %% GENERAL METHODS
  methods
    
    function varargout = subsref(obj, s)
      %% SUBSREF
      
      
      
      % OBJECT(X)
      if strcmp(s(1).type, '()') && length(s) == 1
        [varargout{1:nargout}] = evaluate(obj, s.subs{:});
        
      % Any other case
      else
        [varargout{1:nargout}] = builtin('subsref', obj, s);
        
      end
       
    end
    
  end
  
end
