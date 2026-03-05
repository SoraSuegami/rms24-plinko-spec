"""CUDA Plinko server with CUDA-backed parity computation."""

from pir.plinko.server import Server as CPUServer
from pir.plinko.messages import Query, Response

from ..runtime import answer_query_cuda


class Server(CPUServer):
    """Drop-in replacement for Plinko server answer path using CUDA host code."""

    def answer(self, queries: list[Query]) -> list[Response]:
        responses: list[Response] = []
        p = self.params

        for query in queries:
            parity_0, parity_1 = answer_query_cuda(
                database=self._database,
                entry_size=p.entry_size,
                block_size=p.block_size,
                num_blocks=p.num_blocks,
                mask=query.mask,
                offsets=query.offsets,
            )
            responses.append(Response(parity_0=parity_0, parity_1=parity_1))

        return responses


__all__ = ["Server"]
