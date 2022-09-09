classdef AxesResultTestCase < matlab.unittest.TestCase
  %% AXESRESULTTESTCASE
  
  
  
  %% OBJECT PROPERTIES
  properties
    
    Figure
    
    Layout
    
    Axes
    
  end
  
  
  
  %% SETUP OF TEST CLASS
  methods ( TestClassSetup )
    
    function makeFigure(obj)
      %% MAKEFIGURE
      
      
      
      % In case there is already a figure because this method was called from
      % outside, then we won't create a new figure
      if isempty(obj.Figure)
        obj.Figure = figure();
      end
      
      % Ensure the figure created is invisible for now
      set(obj.Figure, 'Visible', 'off');
      
      % Layout object, also needed
      obj.Layout = tiledlayout(obj.Figure, 'flow');
      
    end
    
  end
  
  
  
  %% SETUP OF EVERY TEST METHOD
  methods ( TestMethodSetup )
    
    function makeAxes(obj)
      %% MAKEAXES
      
      
      
      % Get a new axes object for the tiled layout
      obj.Axes = nexttile(obj.Layout);
      
      % And make it invisible
%       set(obj.Axes, 'Visible', 'off');
      
    end
    
  end
  
  
  
  %% TEARDOWN OF TEST CLASS
  methods ( TestClassTeardown )
    
    function showFigure(obj)
      %% SHOWFIGURE
      
      
      
      % Get figure object
      hf = obj.Figure;
      
      % If there is no figure or if it's not a valid figure
      if isempty(hf) || ~isvalid(hf)
        return
      end
      
      % All things good, so let's set the figure to be visible
      set(hf, 'Visible', 'on');
      
      % And make all axes visible
      set(findobj(hf, 'type', 'axes'), 'Visible', 'on');
      
      % Draw figure
      drawnow();
      
    end
    
  end
  
end
