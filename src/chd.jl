"""
    CHD{K, V} <: AbstractDict{K, V}

Immutable dictionary with keys of type `K` and values of type `V`, backed by a minimal
perfect hash function built with the compress, hash, and displace (CHD) algorithm.
The set of keys is fixed at construction; lookup (`getindex`, `get`, `getkey`, `haskey`),
`length`, iteration, and `copy` are supported. As for `Dict`, keys are compared with `isequal`.

See the constructor `CHD{K, V}(iter; kwargs...)` for how to build one.

# Examples
```jldoctest
julia> using MinimalPerfectHash

julia> chd = CHD("elephant" => 10, "giraffe" => 17);

julia> chd["elephant"]
10

julia> get(chd, "lion", 0)
0
```
"""
struct CHD{K, V}<:AbstractDict{K, V}
    slots::Vector{UInt8}
    keys::Vector{K}
    vals::Vector{V}
    count::Int
    r::Vector{UInt64}
    indices::Vector{UInt16}
end

"""
    chd_keyindex(chd::CHD, key)

Get the index of the `key` in `chd`. Returns -1 if not found.
Keys are compared with `isequal`.
"""
function chd_keyindex(c ::CHD{K, V}, key) ::Int where {K, V}
    r0 = c.r[1]
    h = hash(key) ⊻ r0
    i = h % UInt64(length(c.indices))
    @inbounds ri = c.indices[i+1]

    ri >= UInt16(length(c.r)) && return -1

    @inbounds r = c.r[ri+1]
    ti = (h ⊻ r) % UInt64(length(c.keys))

    @inbounds (c.slots[ti+1] == 0x0) && return -1
    @inbounds isequal(c.keys[ti+1], key) || return -1

    return ti+1
end

@inline function Base.getindex(c ::CHD{K, V}, key) where {K, V}
    ti = chd_keyindex(c, key)
    ti <= 0 && throw(KeyError(key))
    @inbounds return c.vals[ti]
end

@inline function Base.length(c ::CHD) ::Int
    return c.count
end

@inline function Base.iterate(c ::CHD{K, V}, count::Int=1) ::Union{Nothing, Tuple{Pair{K, V}, Int}} where {K, V}
    # skip empty slots
    while (count <= length(c.keys)) && (c.slots[count] == 0x0)
        count += 1
    end
    count > length(c.keys) && return nothing
    return ((c.keys[count] => c.vals[count]), count+1)
end

@inline function Base.in(k, keys ::Base.KeySet{K, CHD{K,V}}) where {K, V}
    ti = chd_keyindex(keys.dict, k)
    return ti > 0
end

@inline function Base.get(h::CHD{K,V}, key, default) where {K, V}
    index = chd_keyindex(h, key)
    @inbounds return (index <= 0) ? default : h.vals[index]::V
end

@inline function Base.getkey(h::CHD{K,V}, key, default) where {K, V}
    index = chd_keyindex(h, key)
    @inbounds return (index <= 0) ? default : h.keys[index]::K
end
