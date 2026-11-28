module BeatingAroundTheBush
using Base: MutableDenseArrayType
export interp, experiment

abstract type Command end

struct Next <: Command end
struct Previous <: Command end
struct Grow <: Command end
struct Trim <: Command end
struct Ascend <: Command end
struct Descend <: Command end
struct JumpPast <: Command end
struct JumpBack <: Command end
struct Input <: Command end
struct Output <: Command end

function parse_expr(text::AbstractString)::Vector{Command}
    commands = Vector{Command}()
    for char in text
        command = describe(Val(char))
        if !isnothing(command)
            push!(commands, command)
        end
    end
    commands
end

describe(::Val)::Nothing = nothing 
describe(::Val{'%'})::Command = Trim()
describe(::Val{'*'})::Command = Grow()
describe(::Val{'>'})::Command = Next()
describe(::Val{'<'})::Command = Previous()
describe(::Val{'v'})::Command = Descend()
describe(::Val{'^'})::Command = Ascend()
describe(::Val{'{'})::Command = JumpPast()
describe(::Val{'}'})::Command = JumpBack()
describe(::Val{'#'})::Command = Input()
describe(::Val{'@'})::Command = Output()

mutable struct Node
    children::Vector{Node}
    parent::Union{Node, Nothing} # This should stay unmutated except at creation.. obviously
    selected::Int
    miss::Int # When you go down but there are no children, we have to keep track of how far down we've gone
end

mutable struct Machine{I<:IO,O<:IO}
    current::Union{Node, Nothing}
    commandpoint::Int
    commands::Vector{Command}
    input::I
    output::O
end

function list_all_nodes_from(root::Node)::Vector{Node}
    nodes = Node[]
    pending = Node[root]
    while !isempty(pending)
        n = pop!(pending)
        push!(nodes, n)
        for i in length(n.children):-1:1
            push!(pending, n.children[i])
        end
    end
    nodes
end

function interp_commands(commands::Vector{Command}; input::IO=stdin, output::IO=stdout)
    root::Node = Node([], nothing, 0, 0)
    m = Machine(root, 1, commands, input, output)
    nodes = Node[]
    pending = Node[]
    while m.commandpoint <= length(commands) && !isnothing(m.current)
        do_command(commands[m.commandpoint], m)
        m.commandpoint += 1

        empty!(nodes)
        empty!(pending)
        push!(pending, root)
        while !isempty(pending)
            n = pop!(pending)
            push!(nodes, n)
            for i in length(n.children):-1:1
                push!(pending, n.children[i])
            end
        end
        for n in nodes
            rand() <= 0.0001 && push!(n.children, Node([], n, 0, 0))
        end
    end
end
 
do_command(::Command, ::Machine) = error("")

do_command(::Trim, m::Machine) = (m.current.children = []; m.current.selected = 0; nothing)
do_command(::Grow, m::Machine) = (push!(m.current.children, Node([], m.current, 0, 0)); nothing)
do_command(::Next, m::Machine) = (m.current.selected = min(length(m.current.children)-1, m.current.selected+1); nothing)
do_command(::Previous, m::Machine) = (m.current.selected = max(0, m.current.selected-1); nothing)
function do_command(::Ascend, m::Machine)
    if isnothing(m.current.parent)
        m.current = nothing
        return nothing
    end
    
    if m.current.miss == 0
        m.current = m.current.parent
    else
        m.current.miss -= 1
    end
    
    nothing
end
function do_command(::Descend, m::Machine)
    if !isempty(m.current.children) && m.current.miss == 0
        m.current = m.current.children[m.current.selected+1] # 1 based arrays
    else
        m.current.miss += 1
    end
    nothing
end
do_command(::Output, m::Machine) = (print(m.output, Char(length(list_all_nodes_from(m.current)) -1)); nothing)
    
function do_command(::Input, m::Machine)
    val::Int = eof(m.input) ? 0 : Int(read(m.input, UInt8))-1
    for _ in 0:val
        do_command(Grow(),m)
    end
end

function do_command(::JumpPast, m::Machine)
    if isempty(m.current.children) && m.current.miss == 0
        m.commandpoint = find_match(m.commands, m.commandpoint, 1)
    end
end

function do_command(::JumpBack, m::Machine)
    if !isempty(m.current.children) || m.current.miss > 0
        m.commandpoint = find_match(m.commands, m.commandpoint, -1)

    end
end

function find_match(commands::Vector{Command}, start::Int, step::Int)::Int
    depth = 0
    i = start
    while 1 <= i <= length(commands)
        c = commands[i]
        if c isa JumpPast
            depth += step
        elseif c isa JumpBack
            depth -= step
        end
        depth == 0 && return i
        i += step
    end
    error("Unmatched bracket")
end

interp(text::String) = (interp_commands(parse_expr(text)); nothing)

function experiment(program::AbstractString, expected::AbstractString;
                     trials::Integer=1000, input::AbstractString="")
    trials > 0 || throw(ArgumentError("trials must be positive"))
    trial_count = Int(trials)
    commands = parse_expr(program)
    matched = Vector{Bool}(undef, trial_count)

    Threads.@threads for i in 1:trial_count
        output = IOBuffer()
        interp_commands(commands; input=IOBuffer(input), output=output)
        matched[i] = String(take!(output)) == expected
    end

    successes = count(matched)
    (successes=successes, trials=trial_count, probability=successes / trial_count)
end

end
