classdef ( Abstract ) ElasticBody < cosseroots.body.Body
  %% ELASTICBODY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = ElasticBody(varargin)
      %% ELASTICBODY
      
      
      
      obj@cosseroots.body.Body(varargin{:});
      
    end
    
  end
  
  
  
  %% OVERRIDEN PROTECTED METHODS
  methods ( Access = protected )
    
    function cobj = copyElement(obj)
      %% COPYELEMENT
      
      
      
      cobj = copyElement@matlab.mixin.Copyable(obj);
      
    end
    
  end
  
end
