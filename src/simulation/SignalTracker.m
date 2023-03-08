classdef SignalTracker < matlab.System
  %% SIGNALTRACKER
  
  
  
  %% CONSTANT PROPERTIES
  properties ( Nontunable )
    
    Name      (1,:) char = 'UNNAMED'
    
    ChunkSize (1,1) double {mustBePositive,mustBeFinite} = 100
    
  end
  
  
  
  %% DEPENDENT PUBLIC PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    Signal
    
  end
  
  
  
  %% CONSTANT INTERNAL PROPERTIES
  properties ( Nontunable , Access = protected )
    
    Index
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    % Array that stores the actual data
    Data
    
    % Size of the incoming data
    Size
    
    % Number of elements of the incoming data
    Numel
    
    % Data type of signal data
    DataType
    
    % Maximum number of samples we can currecntly hold
    MaxSamples
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SignalTracker(varargin)
      %% SIGNALTRACKER
      
      
      setProperties(obj, nargin, varargin{:});
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Signal(obj)
      %% GET.SIGNAL
      
      
      ind = output(obj.Index);
      sz = num2cell(obj.Size(obj.Size > 1));
      v = reshape(obj.Data(:,1:ind), sz{:}, ind);
      
    end
    
  end
  
  
  
  %% CONCRETE SYSTEM METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, d)
      %% SETUPIMPL
      
      
      % Type of data for better allocation
      obj.DataType = class(d);
      % Size and number of elements in data for reconstruction of original data
      obj.Size  = size(d);
      obj.Numel = prod(obj.Size);
      
      % Counter to keep track of the index we are looking at
      obj.Index = Counter();
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      % Pre-populate an array of appropriate size
      obj.Data     = zeros([ obj.Numel , obj.ChunkSize ], obj.DataType);
      
      % Number of how much data we can currently store
      obj.MaxSamples = size(obj.Data, 2);
      
      % Reset index counter as well
      reset(obj.Index);
      
    end
    
    
    function stepImpl(obj, d)
      %% STEPIMPL
      
      
      % Step the index counter
      step(obj.Index);
      % Get index counter to know which entry we are adding data to
      ind = output(obj.Index);
      % Grow our data field in case it's needed
      grow(obj);
      % Store data
      obj.Data(:,ind) = d(:);
      
    end
    
    
    function grow(obj)
      %% GROW
      
      
      % If the index of the current column we are looking at is outside the data
      % range
      if output(obj.Index) >= obj.MaxSamples
        obj.Data = [ obj.Data , zeros([ obj.Numel , obj.ChunkSize ], obj.DataType) ];
        obj.MaxSamples = size(obj.Data, 2);
        
      end
      
    end
    
  end
  
end
