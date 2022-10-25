classdef Algorithm < smms.internal.InternalAccess
  %% ALGORITHM
  
  
  
  %% INTERNAL OBJECT PROPERTIES
  properties ( Access = private )
    
    % Structure of flags of object's state
    Flags = struct( ...
        'IsSetup', false ...
      , 'InUse'  , false ...
    )
    
    % Number of inputs of `STEP` as [ MIN , MAX ]
    NumInputs
    
    % Number of outputs of `STEP` as [ MIN , MAX ]
    NumOutputs
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function delete(obj)
      %% DELETE
      
      
      % Deleting an algorithm object is equal to releaseing it
      release(obj);
      
    end
    
  end
  
  
  
  %% PUBLIC FINAL METHODS
  methods ( Sealed )
    
    function setup(obj, varargin)
      %% SETUP
      
      
      % Validate number of inputs/outputs
      validateNumInputsOutputs(obj, nargin, [], varargin{:});
      
      % If object wasn't in use, we will release it
      if ~flagged(obj, 'InUse')
        release(obj);
      end
      
      % Call user-defined setup implementation
      setupImpl(obj, varargin{:});
      
      % Mark object as set-up
      flag(obj, 'IsSetup');
      
    end
    
    
    function varargout = step(obj, varargin)
      %% STEP
      
      
      % Validate number of inputs/outputs
      validateNumInputsOutputs(obj, nargin, nargout, varargin{:});
      
      % If the algorithm object is in NOT in use (object was just created or was
      % released)
      if ~flagged(obj, 'InUse')
        % Relase object
        release(obj);
        
        % Call one-time setup procedures
        setup(obj, varargin{:});
        
        % Mark object as being used
        flag(obj, 'InUse');
        
        % Finally, reset object
        reset(obj);
        
      end
      
      % Step through the object
      [varargout{1:nargout(obj)}] = stepImpl(obj, varargin{:});
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      % Reset object only if it has been used
      if flagged(obj, 'InUse')
        resetImpl(obj);
      end
      
    end
    
    
    function release(obj)
      %% RELEASE
      
      
      % Call release function
      if flagged(obj, 'InUse')
        releaseImpl(obj);
      end
      
    end
    
    
    function n = nargout(obj)
      %% NARGOUT
      
      
      
      n = getNumOutputs(obj);
      
    end
    
    
    function n = nargin(obj)
      %% NARGIN
      
      
      n = 1 + getNumInputs(obj);
      
    end
    
  end
  
  
  
  %% PROTECTED FINAL METHODS
  methods ( Sealed , Access = {?smms.internal.InternalAccess} )
    
    setProperties(obj, nargs, varargin)
    %% SETPROPERTIES
    %
    % SETPROPERTIES(OBJ, NARGS, NAME1, VALUE1, ...) provides the name-value pair
    % inputs to the algorithm object's constructor. Use this syntax if every
    % input must specify both name and value.
    %
    % SETPROPERTIES(OBJ, NARGS, ARG1, ..., ARGN, PROPNAME1, ..., PROPNAMEN)
    % provides the value-only inputs, which you can follow with the name-value
    % pair inputs to the algorithm object during object construction. Use this
    % syntax if you want to allow users to specify one or more inputs by their
    % values only.
      
  end
  
  
  
  %% BASE CLASS INTERNAL METHODS
  methods ( Access = private )
    
    function validateNumInputsOutputs(obj, nin, nout, varargin)
      %% VALIDATENUMINPUTSOUTPUTS
      
      
      % Validate number of inputs
      numin  = getNumInputs(obj);
      % Too few
      if nin < numin(1)
        throwAsCaller(MException(message('MATLAB:narginchk:notEnoughInputs')));
        
      % Too many
      elseif numin(2) < nin
        throwAsCaller(MException(message('MATLAB:narginchk:tooManyInputs')));
        
      end
      
      % Validate number of outputs only if they are given (this is not the case
      % when validating inputs to the `SETUP` method
      if ~isempty(nout)
        % Validate number of outputs
        numout = getNumOutputs(obj);
      
        % Too few
        if nout < numout(1)
          throwAsCaller(MException(message('MATLAB:nargoutchk:notEnoughOutputs')));

        % Too many
        elseif numout(2) < nout
          throwAsCaller(MException(message('MATLAB:nargoutchk:tooManyOutputs')));
        end
        
      end
      
    end
    
    
    function n = getNumInputs(obj)
      %% GETNUMINPUTS
      
      
      if isempty(obj.NumInputs)
        obj.NumInputs = getNumInputsImpl(obj);
        
      end
      
      n = obj.NumInputs;
      
    end
    
    
    function n = getNumOutputs(obj)
      %% GETNUMOUTPUTS
      
      
      if isempty(obj.NumOutputs)
        obj.NumOutputs = getNumOutputsImpl(obj);
        
      end
      
      n = obj.NumOutputs;
      
    end
    
    
    function n = getNumInputsImpl(obj)
      %% GETNUMINPUTSIMPL
      
      
      % Obtain number of `STEPIMPL`s inputs by inspection
      ml = meta.class.fromName(class(obj)).MethodList;
      ms = ml(strcmp({ml.Name}, 'stepImpl'));
      namesin = ms.InputNames;
      
      % Find `VARARGIN` in the list of inputs
      if any(strcmp('varargin', namesin))
        % Then all but the algorithm object are optional
        n = [ 1 , Inf ];
        
      % No `VARARGIN` so number of arguments can be inferred from list of
      % arguments
      else
        n = [ 1 , 1 ] .* numel(namesin);
        
      end
      
    end
    
    
    function n = getNumOutputsImpl(obj)
      %% GETNUMOUTPUTSIMPL
      
      
      % Obtain number of `STEPIMPL`s outputs by inspection
      ml = meta.class.fromName(class(obj)).MethodList;
      ms = ml(strcmp({ml.Name}, 'stepImpl'));
      namesout = ms.OutputNames;
      
      % Find `VARARGOUT` in the list of outputs
      indVarg = find(strcmp('varargout', namesout), 1, 'first');
      if ~isempty(indVarg)
        n = [ indVarg - 1 , Inf ];
        
      % No `VARARGIN` so number of arguments can be inferred from list of
      % arguments
      elseif numel(namesout) > 1
        n = [ 1 , 1 ] .* numel(namesout);
      % Just one output argument, per definition this can be optional
      else
        n = [ 0 , 1 ];
        
      end
      
    end
    
    
    function flag(obj, k)
      %% FLAG
      
      
      obj.Flags.(k) = true;
      
    end
    
    
    function unflag(obj, k)
      %% UNFLAG
      
      
      obj.Flags.(k) = false;
      
    end
    
    
    function f = flagged(obj, k)
      %% FLAGGED
      
      
      f = obj.Flags.(k);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function releaseImpl(~)
      %% RELEASEIMPL
      
      
    end
    
    
    function resetImpl(~)
      %% RESETIMPL
      
      
    end
    
    
    function setupImpl(~, varargin)
      %% SETUPIMPL
      
      
    end
    
  end
  
  
  
  %% ABSTRACT INTERNAL METHODS
  methods ( Abstract, Access = protected )
    
    varargout = stepImpl(obj, varargin)
    %% STEPIMPL
    
  end
  
end
