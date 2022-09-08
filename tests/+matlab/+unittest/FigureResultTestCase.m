classdef FigureResultTestCase < matlab.unittest.TestCase
  %% FIGURERESULTTESTCASE
  
  
  
  %% OBJECT PROPERTIES
  properties
    
    Figure
    
    Axes
    
  end
  
  
  
  %% SETUP OF EVERY TEST METHOD
  methods ( TestMethodSetup )
    
    function makeFigure(obj)
      %% MAKEFIGURE
      
      
      
      % In case there is already a figure because this method was called from
      % outside, then we won't create a new figure
      if isempty(obj.Figure)
        obj.Figure = figure();
      end
      
      % Ensure the figure created is invisible for now
      set(obj.Figure, 'Visible', 'off');
      
    end
    
  end
  
  
  
  %% TEARDOWN OF EVERY TEST METHODS
  methods ( TestMethodTeardown )
    
    function showFigure(obj)
      %% SHOWFIGURE
      
      
      
      % Get figure object
      hf = obj.Figure;
      
      % If there is no figure or if it's not a valid figure
      if isempty(hf) || ~isvalid(hf)
        return
      end
      
      % All things good, so let's set the figure and its axes to be visible
      set(hf, 'Visible', 'on');
      set(findobj(hf, 'type', 'axes'), 'Visible', 'on');
      
      % Draw figure
      drawnow();
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function prepareAxes(obj)
      %% PREPAREAXES
      
      
      
      % Stop if axes object is already there
      if ~isempty(obj.Axes)
        return
      end
      
      obj.Axes = axes(obj.Figure, 'Visible', 'off');
      
    end
    
  end
  
end
