classdef InverseDynamicsBlock < matlab.System
  %% INVERSEDYNAMICSBLOCK
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Nontunable )
  
    Tree
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = InverseDynamicsBlock(varargin)
      %% INVERSEDYNAMICSBLOCK
      
      
      
      % Support name-value pair arguments when constructing object
      setProperties(obj, nargin, varargin{:}, 'Tree')
      
    end
    
  end
  
  
  
  %% SYSTEM METHODS
  methods ( Access = protected )
    
    tau = stepImpl(obj, q, qdot, qddot, fext)
    %% STEPIMPL
    
  end
  
  
  
  %% INPUT DEFINITIONS
  methods ( Access = protected )
    
    function num = getNumInputsImpl(~)
      %% GETNUMINPUTSIMPL
      %
      % Define total number of inputs for system with optional inputs
      
      
      
      num = 4;
      
    end
    
    
    function flag = isInputSizeMutableImpl(~, ~)
      %% ISINPUTSIZEMUTABLEIMPL
      %
      % Return false if input size cannot change between calls to the System
      % object
      
      
      
      flag = true;
      
    end
    
    
    function flag = isInputComplexityMutableImpl(~, ~)
      %% ISINPUTCOMPLEXITYMUTABLEIMPL
      %
      % Return false if input complexity cannot change between calls to the
      % System object
      
      
      
      flag = false;
      
    end
    
    
    function flag = isInputDataTypeMutableImpl(~, ~)
      %% ISINPUTDATATYPEMUTABLEIMPL
      %
      % Return false if input data type cannot change between calls to the
      % System object
      
      
      
      flag = false;
      
    end
    
  end
  
  
  
  %% OUTPUT DEFINITIONS
  methods ( Access = protected )
    
    function num = getNumOutputsImpl(~)
      %% GETNUMOUTPUTSIMPL
      %
      % Define total number of outputs for system with optional outputs
      
      
      
      num = 1;
      
    end
    
    
    function out = getOutputSizeImpl(obj)
      %% GETOUTPUTSIZEIMPL
      %
      % Return size for each output port
      
      
      
      out = [ obj.Tree.VelocityNumber , 1];
      
    end
    
    
    function out = isOutputComplexImpl(~)
      %% ISOUTPUTCOMPLEXIMPL
      %
      % Return true for each output port with complex data
      
      
      
      out = false;
      
    end
    
    
    function out = isOutputFixedSizeImpl(~)
      %% ISOUTPUTFIXEDSIZEIMPL
      %
      % Return true for each output port with fixed size
      
      
      
      out = true;
      
    end
    
  end
  
end
