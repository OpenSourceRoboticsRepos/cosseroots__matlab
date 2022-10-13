classdef ForwardKinematicsBlock < matlab.System
  %% FORWARDKINEMATICSBLOCK
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Nontunable )
  
    Tree
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = ForwardKinematicsBlock(varargin)
      %% FORWARDKINEMATICSBLOCK
      
      
      
      % Support name-value pair arguments when constructing object
      setProperties(obj, nargin, varargin{:}, 'Tree')
      
    end
    
  end
  
  
  
  %% SYSTEM METHODS
  methods ( Access = protected )
    
    [T, eta, etadot] = stepImpl(obj, q, qdot, qddot)
    %% STEPIMPL
    
  end
  
  
  
  %% INPUT DEFINITIONS
  methods ( Access = protected )
    
    function num = getNumInputsImpl(~)
      %% GETNUMINPUTSIMPL
      %
      % Define total number of inputs for system with optional inputs
      
      
      
      num = 3;
      
    end
    
    
    function validateInputsImpl(~, q, qdot, qddot)
      %% VALIDATEINPUTSIMPL
      %
      % Validate inputs to the step method at initialization
      
      
      
      if ~isempty(q) && ~isnumeric(q)
        error('q must be numeric');
      end
      
      if ~isempty(qdot) && ~isnumeric(qdot)
        error('qdot must be numeric');
      end
      
      if ~isempty(qddot) && ~isnumeric(qddot)
        error('qddot must be numeric');
      end
      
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
      
      
      
      num = 3;
      
    end
    
    
    function [T, eta, etadot] = getOutputSizeImpl(obj)
      %% GETOUTPUTSIZEIMPL
      %
      % Return size for each output port
      
      
      
      T      = [ 4 , 4 , obj.Tree.NumBody ];
      eta    = [ 6 , obj.Tree.NumBody ];
      etadot = [ 6 , obj.Tree.NumBody ];
      
    end
    
    
    function [T, eta, etadot] = isOutputComplexImpl(~)
      %% ISOUTPUTCOMPLEXIMPL
      %
      % Return true for each output port with complex data
      
      
      
      T      = false;
      eta    = false;
      etadot = false;
      
    end
    
    
    function [T, eta, etadot] = isOutputFixedSizeImpl(~)
      %% ISOUTPUTFIXEDSIZEIMPL
      %
      % Return true for each output port with fixed size
      
      
      
      T      = true;
      eta    = true;
      etadot = true;
      
    end
    
  end
  
end
